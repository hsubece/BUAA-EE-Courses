#include <stdio.h>
#include <math.h>
#define N 10
#define M 20
#define pi 3.1415926

struct pinlv
{
	double fu;
	double xiang;
};

double h[N+1], x[N+1];
struct pinlv PL(double w)
{
	double a=0, b=0, fu, xiang;
	int k;
	struct pinlv FX;
	for (k=0; k<=N; k++)
	{
		a=a+h[k]*cos(-k*w);
		b=b+h[k]*sin(-k*w);
	}
	fu=sqrt(a*a+b*b);
	xiang=atan(b/a);
	if ((a<0)&(b>0))	xiang=xiang+pi;
	if ((a<0)&(b<0))	xiang=xiang-pi;
	FX.fu=fu;
	FX.xiang=xiang;
	return(FX);
}

int main()
{
	int i,j,y;
	double w0,fup=0,xip=0;
	struct pinlv FX[M + 1];
	FILE *fp = fopen("result.csv","w");
	FILE *fa = fopen("fp.txt","w+");
	FILE *fz = fopen("xp.txt","w+");
	h[-1] = 0;
	h[-2] = 0;
	for (i = -1; i <= N; i++) x[i] = 0;
	x[0] = 1;
	for (i = 0; i <= N; i++) h[i] = 1.3*h[i - 1] - 0.4*h[i - 2] + x[i - 1];
	fprintf(fp, "单位样值响应\n");
	fprintf(fp, "激励x[i],响应y[i]\n");
	for (i = 0; i <= N; i++) fprintf(fp, "%6.3f,%6.3f\n", x[i], h[i]);
	fprintf(fp, "幅频相频特性\n");
	fprintf(fp, "w0,幅度值,相位值\n");
	for (j = 0; j <= M; j++)
	{
		w0 = j*0.1*pi;
		FX[j].fu = PL(w0).fu;
		fup=70*PL(w0).fu;
		FX[j].xiang = PL(w0).xiang;
		xip=40*(5+PL(w0).xiang);
		for(y=0;y<fup;y++) fprintf(fa," ");
		fprintf(fa," *\n");
		for(y=0;y<xip;y++) fprintf(fz," ");
		fprintf(fz," *\n");
		fprintf(fp, "%6.3f,%6.3f,%6.3f\n", w0, FX[j].fu, FX[j].xiang);
		
	}
	fclose(fp);
}
