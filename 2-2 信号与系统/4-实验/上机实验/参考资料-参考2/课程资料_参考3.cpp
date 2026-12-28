#include<math.h>
#include<stdio.h> 
int main()
{	double m,ans=0.0,w,f=1;
	int x,n;
	FILE *fp;
	FILE *fa;
	fp=fopen("4f1.xls","w+");
	fa=fopen("4f1.txt","w+");
	for(w=-10.00;w<=10.00;w=w+0.01)
    {
		for(n=-1000;n<=1000;n++)//此种情况包括n=0 
    	{
			if(n==0&&-1.57<(w-2*3.14*n*f)&&(w-2*3.14*n*f)<1.57)  
    		ans=ans+f*0.01*cos(w-2*n*3.14*f);
    		if(n!=0&&-1.57<(w-2*n*3.14*f)&&(w-2*n*3.14*f)<1.57)//F（w）是一个分段区间，所以还要判断 
			ans=ans+sin(n*3.14*0.01*f)*cos(w-2*n*3.14*f)/(n*3.14) ;
			else;
	    }
		if(w>-1.57&&w<1.57)
		ans=ans*100/f;
		else ans=0;
		m=ans*400;
		for(x=0;x<m;x++) fprintf(fa," ");
		fprintf(fa," *\n");
    	printf("W=%.6f,%.6f\n",w,ans);
		fprintf(fp,"%.6f\t%.6f\n",w,ans);
		ans=0;//注意每次进入下一个t需要先把ans置零，去掉前面函数的影响 
  }

} 
