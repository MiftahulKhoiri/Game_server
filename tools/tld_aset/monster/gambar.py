import sys,torch,hashlib,os,time
sys.path.insert(0,"/tmp/monster/gen"); from kepala import *
from diffusers import Flux2KleinPipeline,Flux2Transformer2DModel,AutoencoderKLFlux2,FlowMatchEulerDiscreteScheduler
from PIL import Image
P=baca(sys.argv[1]); D="/tmp/monster/hf/klein/"; O="/tmp/monster/konsep/"; R=int(os.environ.get("RES","640"))
P=[q for q in P if not os.path.exists(O+"%s_%d.png"%(q[0],q[1]))]
if not P: sys.exit()
cfg=Flux2Transformer2DModel.load_config(D+"transformer")
with torch.device("meta"): tr=Flux2Transformer2DModel.from_config(cfg)
alir(tr,D+"transformer/diffusion_pytorch_model.safetensors",["transformer_blocks","single_transformer_blocks"]); tr.eval()
vae=AutoencoderKLFlux2.from_pretrained(D+"vae",torch_dtype=torch.float32)
pp=Flux2KleinPipeline(scheduler=FlowMatchEulerDiscreteScheduler.from_pretrained(D+"scheduler"),vae=vae,text_encoder=None,tokenizer=None,transformer=tr,is_distilled=True)
for n,s,p,ref in P:
    t=time.time(); e=torch.load("/tmp/monster/emb/%s.pt"%hashlib.md5(p.encode()).hexdigest())
    kw={}
    if ref: kw["image"]=[Image.open(O+x).convert("RGB") for x in ref.split(",")]
    with torch.no_grad(), torch.autocast("cpu",torch.bfloat16):
        im=pp(prompt_embeds=e,height=R,width=R,num_inference_steps=4,guidance_scale=1.0,generator=torch.Generator().manual_seed(s),**kw).images[0]
    im.save(O+"%s_%d.png"%(n,s)); print("gambar",n,s,round(time.time()-t),"dtk",flush=True)
