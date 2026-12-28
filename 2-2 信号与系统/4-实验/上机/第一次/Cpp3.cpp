#include <stdio.h>

float u(float t);
float f1(float t);
float f2(float t); 

main()
{
  float Ts=0.1;
  float result;
  float i,j;
  FILE *fp;
  fp=fopen("14021022.xls","w+");
  for(i=-2;i<=6;i=i+Ts)  
  {
    for(result=0,j=0;j<=4;j=j+Ts)
    {
      result+=Ts*f2(j)*f1(i-j); 	
    }
    printf("%.1f\t%.3f\n",i,result);
    fprintf(fp,"%.1f\t%.3f\n",i,result);
  }
  fclose(fp);
}


float u(float t) 
{     
  if(t>=0) 
    return 1;     
  else     
	return 0; 
} 

float f1(float t) 
{     
  return (u(t+2)-u(t-2)); 
} 

float f2(float t) 
{     
  return (t*(u(t)-u(t-2))+(4-t)*(u(t-2)-u(t-4))); 
} 
