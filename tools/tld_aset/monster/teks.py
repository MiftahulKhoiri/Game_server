import sys,torch,hashlib,os,resource
sys.path.insert(0,"/tmp/monster/gen"); from kepala import *
from transformers import AutoConfig,Qwen3ForCausalLM,AutoTokenizer
from diffusers import Flux2KleinPipeline
P=baca(sys.argv[1]); D="/tmp/monster/hf/klein/"
cfg=AutoConfig.from_pretrained(D+"text_encoder")
with torch.device("meta"): te=Qwen3ForCausalLM(cfg)
isi(te,D+"text_encoder"); te.tie_weights()
rot=type(te.model.rotary_emb)(cfg); te.model.rotary_emb=rot; te.eval()
pp=Flux2KleinPipeline(scheduler=None,vae=None,text_encoder=te,tokenizer=AutoTokenizer.from_pretrained(D+"tokenizer"),transformer=None)
with torch.no_grad():
  for n,s,p,_ in P:
    f="/tmp/monster/emb/%s.pt"%hashlib.md5(p.encode()).hexdigest()
    if os.path.exists(f): continue
    e,_t=pp.encode_prompt(prompt=p,device="cpu",max_sequence_length=256); torch.save(e.to(torch.bfloat16),f); print("teks",n,e.shape,flush=True)
print(resource.getrusage(resource.RUSAGE_SELF).ru_maxrss//1024,"MB")
