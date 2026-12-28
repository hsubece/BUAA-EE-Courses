#include "stdio.h"
float u(float t)
{
	if(t>=0) return(1);
	else return(0);
}
float f1(float t)
{
	return(u(t+2)-u(t-2));
}

float f2(float t)
{
	return(t*(u(t)-u(t-2))+(4-t)*(u(t-2)-u(t-4)));
}

void main()
{
	double i,j,ans=0;
	FILE *fp;
	fp=fopen("juanji.xls","w+");
	int n=0;
	double delta=0.1;
	for(i=-2;i<=6;i=i+delta)
	{
		ans=0;
		for(j=0;j<=4;j=j+delta)
			ans=ans+f2(j)*f1(i-j)*delta;
		printf("t=%.1f,r(t)=%.2f\n",i,ans);
		fprintf(fp,"%3.1f\t%4.2f\n",i,ans);
	}
}


