#include<math.h>
#include<stdio.h> 
int main()
{	double i,m,ans;
	FILE *fp;
	FILE *fa;
	fp=fopen("1Fw.xls","w+");
	fa=fopen("1Fw.txt","w+");
	int x;
	for(i=-1.57;i<=1.57;i=i+0.01)
	{
		ans=cos(i);
		m=ans*400;
		for(x=0;x<m;x++) fprintf(fa," ");
		fprintf(fa," *\n");
		printf("t=%.2f,r(t)=%.2f\n",i,ans);
		fprintf(fp,"%.2f\t%.2f\n",i,ans);
	}
}
