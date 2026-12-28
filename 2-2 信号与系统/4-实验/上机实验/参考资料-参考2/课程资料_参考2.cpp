#include<math.h>
#include<stdio.h> 
int main()
{	double i,m,ans=0,t;
	FILE *fp;
	FILE *fa;
	fp=fopen("2ft.xls","w+");
	fa=fopen("2ft.txt","w+");
	int x;
	for(t=-20.0;t<=20.0;t=t+0.1)
    {
		for(i=0;i<=1.57;i=i+0.01)
    	ans=ans+(cos(i)*cos(i*t)*0.01)/3.14;//不能写成cosi，要写成cos（i） 
		m=ans*1500; 
		for(x=0;x<m;x++) fprintf(fa," ");
		fprintf(fa," *\n");
		fprintf(fp,"%.3f\t%.4f\n",t,ans);
		ans=0;//注意每次进入下一个t需要先把ans置零，去掉前面函数的影响 
  }

} 
