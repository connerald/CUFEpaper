"""Generate synthetic data, regression rows and vector figures. Run from repo root."""
from pathlib import Path
import csv

import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.font_manager import FontProperties
from matplotlib.text import Text

OUT = Path("build/thesis-data")
OUT.mkdir(parents=True, exist_ok=True)
rng = np.random.default_rng(20270515)
N, T = 240, 12
years = np.arange(2011, 2011 + T)
firms = np.arange(N)
trend = np.arange(T)[None, :]


def shocks():
    return rng.normal(size=(N, T))


def panel():
    skill = rng.normal(size=(N, 1))
    high = np.broadcast_to((firms[:, None] % 2).astype(float), (N, T))
    state = np.broadcast_to((firms[:, None] % 3 == 0).astype(float), (N, T))
    size = 21 + .8*skill + .06*trend + .2*shocks() + .4*state
    lev = np.clip(.43 + .06*state + .12*shocks(), .03, .90)
    roa = .055 + .01*skill - .05*(lev-.43) + .04*shocks()
    # Text proxy with a changing denominator. No actual annual reports are used.
    length = rng.integers(15000, 45001, (N, T))
    hits = rng.poisson(length/10000 * np.exp(.65 + .23*skill + .11*trend + .47*shocks()))
    digital = np.log1p(10000*hits/length)
    rd = np.clip(1.3 + .6*digital + .24*skill + 3*roa + .75*shocks(), 0, None)
    log_rate = (-.6 + .31*skill + .03*trend + (.14 + .32*high)*digital
                + .21*rd + .23*(size-21) - .55*lev + 1.4*roa + .35*shocks())
    patents = rng.poisson(np.exp(log_rate))
    return dict(Hits=hits, Length=length, Patents=patents, Y=np.log1p(patents),
                Digital=digital, Size=size, Lev=lev, ROA=roa, RD=rd, High=high, SOE=state)


data = panel()
with (OUT / "panel.csv").open("w", newline="", encoding="utf-8") as f:
    writer = csv.writer(f)
    writer.writerow(["firm", "year", *data])
    writer.writerows(zip(np.repeat(firms+1, T), np.tile(years, N),
                         *(v.ravel() for v in data.values())))


def center(a, fe):
    """Projection for a balanced rectangular panel (all subsets below stay balanced)."""
    if fe == "both":
        return a - a.mean(1, keepdims=True) - a.mean(0, keepdims=True) + a.mean()
    if fe == "firm":
        return a - a.mean(1, keepdims=True)
    return a - a.mean()


controls = ["Digital", "Size", "Lev", "ROA"]


def fit(x=controls, y="Y", fe="both", subset=slice(None), lag=False, stop=T, trim=False):
    def extract(k):
        a = data[k][subset, :stop]
        if trim:
            a = a.clip(*np.quantile(a, [.01, .99]))
        return a

    dep = extract(y)[:, int(lag):]
    n, t = dep.shape
    X = np.column_stack([center(extract(k)[:, :t], fe).ravel() for k in x])
    Y = center(dep, fe).ravel()
    coeff = np.linalg.lstsq(X, Y, rcond=None)[0]
    resid = Y - X @ coeff
    # Enterprise-clustered sandwich covariance, CR1 accounting for absorbed effects.
    score = (X * resid[:, None]).reshape(n, t, -1).sum(axis=1)
    bread = np.linalg.inv(X.T @ X)
    k = len(x) + {"none": 1, "firm": n, "both": n+t-1}[fe]
    cov = bread @ (score.T @ score) @ bread * n/(n-1) * (n*t-1)/(n*t-k)
    se = np.sqrt(np.diag(cov))
    return dict(est=dict(zip(x, zip(coeff, se))), n=n*t, firm=fe != "none",
                time=fe == "both", r2=1-resid@resid/(Y@Y))


def rows(name, values):
    # The main TeX file terminates the last row just before its closing rule.
    lines = [" & ".join(map(str, row)) for row in values]
    sep = r" \\" + "\n"
    (OUT / (name + ".tex")).write_text(sep.join(lines) + "\n", encoding="utf-8")


def models(name, fits):
    result = []
    for key in controls + ["RD"]:
        if not any(key in f["est"] for f in fits):
            continue
        coef, err = [r"\textit{"+key+"}"], [""]
        for f in fits:
            if key not in f["est"]:
                coef.append("")
                err.append("")
                continue
            b, s = f["est"][key]
            stars = "*" * sum(abs(b/s) > v for v in (1.645, 1.960, 2.576))
            coef.append(f"{b:.3f}" + (r"\textsuperscript{"+stars+"}" if stars else ""))
            err.append(f"({s:.3f})")
        result.extend([coef, err])
    for label, k in [("企业效应", "firm"), ("年份效应", "time")]:
        result.append([label] + ["是" if f[k] else "否" for f in fits])
    result.append(["观测数"] + [f["n"] for f in fits])
    result.append([r"\(R^2\)"] + [f"{f['r2']:.3f}" for f in fits])
    rows(name, result)


base = [fit(controls[:1], fe="none"), fit(fe="none"), fit(fe="firm"),
        fit(controls[:1]), fit(controls[:2]), fit()]
robust = [fit(y="Patents"), fit(lag=True), fit(trim=True), fit(stop=9)]
channel = [fit(), fit(y="RD"), fit(controls + ["RD"])]
groups = [fit(subset=data[key][:, 0] == g) for key in ("High", "SOE") for g in (0, 1)]
models("basic", base[:2])
models("baseline", base)
models("robust", robust)
models("channel", channel)
models("groups", groups)
models("groups-short", groups[:2])
keys = ["Y", *controls, "RD", "Patents"]
rows("summary", [[r"\textit{"+k+"}", *(f"{v:.3f}" for v in
                   (a.mean(), a.std(ddof=1), a.min(), np.median(a), a.max()))]
                 for k in keys for a in [data[k]]])
corr = np.corrcoef([data[k].ravel() for k in keys[:-1]])
rows("corr", [[r"\textit{"+k+"}", *[f"{v:.3f}" if j <= i else ""
              for j, v in enumerate(corr[i])]] for i, k in enumerate(keys[:-1])])
rows("participation", [[label, int(mask.sum()), *(f"{data[k][mask].mean():.3f}"
                     for k in ("Digital", "Size", "RD", "ROA"))]
                     for label, mask in [("零申请", data["Patents"] == 0),
                                         ("有申请", data["Patents"] > 0)]])
rows("sample", [[str(years[j])+"年", data["Length"][0, j], data["Hits"][0, j],
                 f"{data['Digital'][0, j]:.3f}", data["Patents"][0, j],
                 f"{data['Y'][0, j]:.3f}"] for j in range(6)])
annual = []
for j, year in enumerate(years):
    a = data["Patents"][:, j]
    annual.append([str(year)+"年", *(f"{data[k][:, j].mean():.3f}" for k in
                   ("Digital", "RD", "Patents")), int((a == 0).sum()), int(a.sum())])
rows("annual", annual)
# One long industry-like stratification by initial firm size, four consecutive blocks.
bins = np.array_split(data["Size"][:, 0].argsort(), 12)
detail = []
for i, ix in enumerate(bins, 1):
    for j in range(0, T, 3):
        detail.append([i, f"{years[j]}--{years[j+2]}年", len(ix)*3,
                       *(f"{data[k][ix, j:j+3].mean():.3f}" for k in ("Digital", "RD", "Patents"))])
rows("detail", detail)
for label, fs in [("base", base), ("robust", robust), ("channel", channel), ("groups", groups)]:
    print(label, [(round(float(f["est"]["Digital"][0]), 4),
                   round(float(f["est"]["Digital"][1]), 4)) for f in fs])
print(annual[0], annual[-1], "zero", (data["Patents"] == 0).sum(), "correlation", corr[0, 1])
# The prose quotes selected results. A changed simulation must trigger a review.
np.testing.assert_allclose(
    [f["est"]["Digital"][0] for f in base + robust + channel + groups],
    [.5139, .2727, .2801, .2377, .2373, .2359, .9975, -.0366, .2331, .2558,
     .2359, .6324, .1515, .0855, .3678, .2503, .2068], rtol=0, atol=.00005)
np.testing.assert_allclose(base[-1]["est"]["Digital"][0] - channel[-1]["est"]["Digital"][0],
                           channel[1]["est"]["Digital"][0] * channel[2]["est"]["RD"][0])


def chart(name, xlabel, ylabel, width=5.35, height=2.45):
    fig, ax = plt.subplots(figsize=(width, height))
    fig.subplots_adjust(left=.13 if width > 4 else .19, bottom=.21, right=.97, top=.86)
    ax.spines[["top", "right"]].set_visible(False)
    ax.set_title(ylabel, loc="left", pad=7)
    ax.set_xlabel(xlabel, loc="right")
    return fig, ax, name


def save(fig, ax, name):
    for text in fig.findobj(Text):
        text.set_fontproperties(FontProperties(fname="fonts/simsun.ttc", size=10.5))
    fig.savefig(OUT / (name + ".pdf"), metadata={"CreationDate": None})
    plt.close(fig)


plt.rcParams.update({"pdf.fonttype": 42, "axes.unicode_minus": False})
fig, ax, name = chart("time", "年份", "数字化指标均值")
for g, style, label in [(0, "o-", "低依赖"), (1, "s--", "高依赖")]:
    ax.plot(years, data["Digital"][data["High"][:, 0] == g].mean(0),
            style, color="black", ms=4, label=label)
ax.set_xticks(years[::2])
ax.legend(frameon=False, ncol=2, loc="upper left")
save(fig, ax, name)
for key, xlabel, edges in [("Digital", "数字化指标", np.arange(0, 4.01, .25)),
                          ("Y", "申请量对数", np.arange(0, 5.01, .25))]:
    assert data[key].max() < edges[-1]
    fig, ax, name = chart("hist"+key, xlabel, "观测数", 2.92, 2.15)
    ax.hist(data[key].ravel(), bins=edges, color=".73", ec="black", lw=.7)
    save(fig, ax, name)
x, y = (center(data[k], "both").ravel() for k in ("Digital", "Y"))
parts = np.array_split(x.argsort(), 20)
fig, ax, name = chart("bins", "数字化指标偏差", "创新产出偏差均值")
ax.plot([x[p].mean() for p in parts], [y[p].mean() for p in parts], "ko", ms=4)
ax.axhline(0, lw=.7, ls="--", color=".4")
save(fig, ax, name)
fig, ax, name = chart("effects", "估计系数", "数字化指标的分组估计与区间")
fig.subplots_adjust(left=.21)
b, s = np.array([f["est"]["Digital"] for f in groups]).T
ax.errorbar(b, range(4), xerr=1.96*s, fmt="ko", capsize=4)
ax.set_yticks(range(4), ["低依赖", "高依赖", "非国有", "国有"])
ax.set_ylim(-.5, 3.5)
ax.axvline(0, lw=.7, ls="--", color=".4")
save(fig, ax, name)
fig, ax, name = chart("zero", "年份", "无申请记录的企业占比（%）", height=1.95)
ax.bar(years, [(data["Patents"][:, j] == 0).mean()*100 for j in range(T)],
       color=".7", ec="black", width=.6)
ax.set_xticks(years[::2])
save(fig, ax, name)
