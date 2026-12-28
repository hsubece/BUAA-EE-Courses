#include<stdio.h>
#include<math.h>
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

int main()
{
	double i,j,m,ans=0;
	FILE *fp;
	FILE *fa;
	fp=fopen("juanji16021041.xls","w+");
	fa=fopen("juanji16021041.txt","w+");
	int x,n=0;
	double dt=0.1;
	for(i=-2;i<=6;i=i+dt)
	{
		ans=0;
		for(j=0;j<=4;j=j+dt)
			ans=ans+f2(j)*f1(i-j)*dt;
			m=ans*30;
	for(x=0;x<m;x++) fprintf(fa," ");
	fprintf(fa," *\n");
	fprintf(fp,"%3.1f\t%4.2f\n",i,ans);
} 
}


