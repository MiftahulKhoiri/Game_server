// gambar gaussian (ortografis, komposit depan->belakang) & z-buffer segitiga. gcc -O3 -march=native -shared -fPIC -o lukis.so lukis.c -lm
#include <math.h>
#include <stdlib.h>
#include <string.h>
void segitiga(int nf,const int*F,const float*P,int S,float*Z){ // P: x,y piksel, z kedalaman (kecil=dekat)
 for(int i=0;i<S*S;i++)Z[i]=1e9;
 for(int t=0;t<nf;t++){const float*a=P+3*F[3*t],*b=P+3*F[3*t+1],*c=P+3*F[3*t+2];float A=(b[0]-a[0])*(c[1]-a[1])-(b[1]-a[1])*(c[0]-a[0]);if(fabsf(A)<1e-9)continue;
  int x0=fmaxf(0,floorf(fminf(a[0],fminf(b[0],c[0])))),x1=fminf(S-1,ceilf(fmaxf(a[0],fmaxf(b[0],c[0])))),y0=fmaxf(0,floorf(fminf(a[1],fminf(b[1],c[1])))),y1=fminf(S-1,ceilf(fmaxf(a[1],fmaxf(b[1],c[1]))));
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float u=((x-a[0])*(c[1]-a[1])-(y-a[1])*(c[0]-a[0]))/A,v=((b[0]-a[0])*(y-a[1])-(b[1]-a[1])*(x-a[0]))/A;if(u<-1e-4||v<-1e-4||u+v>1.0001)continue;float z=a[2]+u*(b[2]-a[2])+v*(c[2]-a[2]);if(z<Z[y*S+x])Z[y*S+x]=z;}}}
void gaussian(int n,const int*urut,const float*X,const float*C2,const float*W,const float*O,int S,float*I,float*T){ // X px,py ; C2 kovarian 2D (xx,xy,yy) piksel; I rgb, T transmitansi
 memset(I,0,sizeof(float)*3*S*S);for(int i=0;i<S*S;i++)T[i]=1;
 for(int q=0;q<n;q++){int g=urut[q];float xx=C2[3*g]+.09f,xy=C2[3*g+1],yy=C2[3*g+2]+.09f,D=xx*yy-xy*xy;if(D<=1e-9)continue;float ia=yy/D,ib=-xy/D,ic=xx/D;float r1=3*sqrtf(xx),r2=3*sqrtf(yy);float px=X[2*g],py=X[2*g+1];
  int x0=fmaxf(0,ceilf(px-r1)),x1=fminf(S-1,floorf(px+r1)),y0=fmaxf(0,ceilf(py-r2)),y1=fminf(S-1,floorf(py+r2));
  for(int y=y0;y<=y1;y++)for(int x=x0;x<=x1;x++){float t=T[y*S+x];if(t<.003f)continue;float dx=x-px,dy=y-py,e=ia*dx*dx+2*ib*dx*dy+ic*dy*dy;if(e>9)continue;float a=O[g]*expf(-.5f*e);float*c=I+3*(y*S+x);for(int k=0;k<3;k++)c[k]+=t*a*W[3*g+k];T[y*S+x]=t*(1-a);}}}
