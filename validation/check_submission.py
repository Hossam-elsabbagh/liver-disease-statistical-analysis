"""Independent numerical and artifact checks. Run from the repository root with Python 3."""
from pathlib import Path
from zipfile import ZipFile
from xml.etree import ElementTree as ET
import numpy as np
import pandas as pd
from scipy import stats
from bs4 import BeautifulSoup
import pymupdf
import re

if not __debug__:
    raise RuntimeError("Run validation without Python optimization so assertions are enabled.")

def table(key):
    return pd.read_csv(f"outputs/tables/{key}.csv")

def close(a,b):
    np.testing.assert_allclose(a,b,rtol=1e-8,atol=0)

raw=pd.read_csv("data/indian_liver_patient.csv")
if Path("indian_liver_patient.csv").exists():
    pd.testing.assert_frame_equal(raw,pd.read_csv("indian_liver_patient.csv"))
assert raw.shape==(583,11) and raw.duplicated().sum()==13
assert raw.isna().sum().sum()==raw.iloc[:,9].isna().sum()==4
age,gender,tb,db,alp,alt,ast,tp,alb,ratio,outcome=[raw[c] for c in raw]
case=outcome==1
assert case.sum()==416 and (outcome==2).sum()==167
def group(key,x,masks):
    t=table("task_"+key)
    for row,m in zip(t.itertuples(),masks,strict=True):
        z=x[m].dropna()
        close([row.n,row.mean,row.median,row.sd],[len(z),z.mean(),z.median(),z.std()])
def rates(key,masks):
    for row,m in zip(table("task_"+key).itertuples(),masks,strict=True):
        close([row.n,row.Cases,row.Proportion],[m.sum(),case[m].sum(),case[m].mean()])
def corr(key,pairs):
    for row,(x,y) in zip(table("task_"+key).itertuples(),pairs,strict=True):
        close([row.Paired_n,row.Spearman_rho],[len(x),stats.spearmanr(x,y).statistic])
disease=[case,~case]
sex=[gender=="Female",gender=="Male"]
for k,x in zip([1,2,3,4,7],[tb,age,alt,alb,ratio]):
    group(f"1_{k}",x,disease)
close(table("task_1_5").Proportion,[case.mean(),1-case.mean()])
group("1_6",alb,[age.notna()])
for key in ["1_8","2_1_3"]:
    rates(key,sex)
corr("1_9",[(alt,ast)])
corr("1_10",[(age[m],alb[m]) for m in disease])
rates("2_1_1",[pd.qcut(tb,4,labels=False)==i for i in range(4)])
valid=db<=tb
corr("2_1_2",[(db,alp),(db[valid],alp[valid])])
corr("2_1_4",[(age,alb),(age,tp)])
a,b,c=tb>tb.median(),alt>alt.median(),alb<=alb.median()
rates("2_1_5",[~a&~b,a^b,a&b&~c,a&b&c])
corr("2_2_1",[(age,alt)])
corr("2_2_2",[(alb,tp)])
group("2_2_3",ast,sex)
group("2_2_4",alp,disease)
rates("2_2_5",[m&s for m in [age<35,age.between(35,54),age>=55] for s in sex])
for row,x in zip(table("welch_results").itertuples(),[tb,alb],strict=True):
    test=stats.ttest_ind(x[case],x[~case],equal_var=False)
    close([row.Difference,row.t,row.df,row.P_value,row.CI_lower,row.CI_upper],
          [x[case].mean()-x[~case].mean(),test.statistic,test.df,test.pvalue,*test.confidence_interval()])
print("20 descriptive and association tasks and both Welch tests passed.")

def r_indices(seed,count,n):
    # Match R's Mersenne Twister initialization and rejection sampler for 583 rows.
    state=[]
    for i in range(675):
        seed=(69069*seed+1) % (2**32)
        if i>=51:
            state.append(seed)
    rng=np.random.RandomState()
    rng.set_state(("MT19937",np.array(state,dtype=np.uint32),624,0,0.0))
    indices=[]
    while len(indices)<count:
        index=(int(rng.randint(0,2**32,dtype=np.uint32))>>16)&((1<<(n-1).bit_length())-1)
        if index<n:
            indices.append(index)
    return indices
for i,(n,k,seed) in enumerate([(15,25,30701),(100,25,30702),(10,20,30703)],1):
    t=table(f"task_4_{i}")
    x=age.to_numpy()[r_indices(seed,k*n,len(age))].reshape(k,n)
    mean=x.mean(axis=1)
    sd=x.std(axis=1,ddof=1)
    half=stats.t.ppf(.975,n-1)*sd/np.sqrt(n)
    for actual,expected in [(t.Mean,mean),(t.SD,sd),(t.Lower,mean-half),(t.Upper,mean+half),(t.Width,2*half)]:
        close(actual,expected)
    hit=abs(mean-age.mean())<=half
    np.testing.assert_array_equal(t.Contains,hit)
    summary=table("coverage").iloc[i-1]
    close([summary.Coverage,summary.Mean_width,summary.Population_mean],[hit.mean(),2*half.mean(),age.mean()])
    print(f"4.{i} reproduced {hit.sum()}/{k}, width {2*half.mean():.4f}")
h=BeautifulSoup(Path("notebook/Liver_Disease_Analysis.html").read_text(encoding="utf8"),"html.parser")
keys=[f"1.{i}" for i in range(1,11)]
keys += [f"2.{a}.{i}" for a in (1,2) for i in range(1,6)]
keys += ["3.1","3.2","4.1","4.2","4.3"]
sections=[s for s in h.select(".level3") if s.h3 and re.match(r"^\d+\.",s.h3.get_text(strip=True))]
assert [s.h3.get_text(strip=True).split()[0] for s in sections]==keys
pdf=pymupdf.open("report/Liver_Disease_Report.pdf")
report=" ".join(p.get_text() for p in pdf)
assert len(pdf)==24 and "202300877" in report
for s in sections:
    key=s.h3.get_text().split()[0]
    assert s.img and s.img.get("src","").startswith("data:image/") and s.table,key
    assert "Interpretation." in s.get_text(" ",strip=True) and key in report,key
with ZipFile("presentation/Liver_Disease_Presentation.pptx") as z:
    assert z.testzip() is None
    for i in range(1,31):
        slide=ET.fromstring(z.read(f"ppt/slides/slide{i}.xml"))
        assert "".join(slide.itertext()).strip()
        assert z.read(f"ppt/notesSlides/notesSlide{i}.xml")
print("25 HTML task sections, report task labels and 30 slides with notes checked.")

files=[Path("notebook/Liver_Disease_Analysis.Rmd"),Path("report/Liver_Disease_Report.pdf"),
       Path("presentation/Liver_Disease_Presentation.pptx")]
with ZipFile("DSAI307_Submission.zip") as z:
    assert sorted(z.namelist())==sorted(p.name for p in files)
    for path in files:
        archived=z.read(path.name)
        current=path.read_bytes()
        if path.suffix==".Rmd":
            archived=archived.replace(b"\r\n",b"\n")
            current=current.replace(b"\r\n",b"\n")
        assert archived==current,f"Outdated ZIP entry: {path.name}"
guide=Path("DSAI307_Submission.md").read_text(encoding="utf8")
for target in re.findall(r"/(?:blob/main|tree/main|raw/refs/heads/main)/([^)]*)\)",guide):
    assert Path(target).exists(),target
assert all(str(p.as_posix()) in guide for p in files)
print("Submission archive matches the three deliverables. Local guide paths exist.")
