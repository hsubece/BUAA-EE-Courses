#include<stdio.h>
#include<stdlib.h>
#include<time.h>
#include<windows.h>
int a[1010][1010],b[1010][1010],cc[1010][1010];
int (*c)[1010];
int a11[1010][1010],a12[1010][1010],a21[1010][1010],a22[1010][1010];
int b11[1010][1010],b12[1010][1010],b21[1010][1010],b22[1010][1010];
int c11[1010][1010],c12[1010][1010],c21[1010][1010],c22[1010][1010];
int s1[1010][1010],s2[1010][1010],s3[1010][1010],s4[1010][1010],s5[1010][1010],s6[1010][1010],s7[1010][1010],s8[1010][1010],s9[1010][1010],s10[1010][1010];
int p1[1010][1010],p2[1010][1010],p3[1010][1010],p4[1010][1010],p5[1010][1010],p6[1010][1010],p7[1010][1010]; 
int strassen(int n,int aa[1010][1010],int bb[1010][1010],int (*r)[1010])
{
	if(n==0) 
	return ;
	int i,j;
	int h=n/2;
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	{
		a11[i][j]=aa[i][j];
		a12[i][j]=aa[i][j+n/2];
		a21[i][j]=aa[i+n/2][j];
		a22[i][j]=aa[i+n/2][j+n/2];
		b11[i][j]=bb[i][j];
		b12[i][j]=bb[i][j+n/2];
		b21[i][j]=bb[i+n/2][j];
		b22[i][j]=bb[i+n/2][j+n/2];
	}
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	{
		s1[i][j]=b12[i][j]-b22[i][j];
		s2[i][j]=a11[i][j]+a12[i][j];
		s3[i][j]=a21[i][j]+a22[i][j];
		s4[i][j]=b21[i][j]-b11[i][j];
		s5[i][j]=a11[i][j]+a22[i][j];
		s6[i][j]=b11[i][j]+b22[i][j];
		s7[i][j]=a12[i][j]-a22[i][j];
		s8[i][j]=b12[i][j]+b22[i][j];
		s9[i][j]=a11[i][j]-a21[i][j];
		s10[i][j]=b11[i][j]+b12[i][j];
	} 
	strassen(h,a11,s1,p1);
	strassen(h,s2,b22,p2);
	strassen(h,s3,b11,p3);
	strassen(h,a22,s4,p4);
	strassen(h,s5,s6,p5);
	strassen(h,s7,s8,p6);
	strassen(h,s9,s10,p7);
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	{
		c11[i][j]=p5[i][j]+p4[i][j]-p2[i][j]+p6[i][j];
		c12[i][j]=p1[i][j]+p2[i][j];
		c21[i][j]=p3[i][j]+p4[i][j];
		c22[i][j]=p1[i][j]+p5[i][j]-p3[i][j]-p7[i][j];
	} 
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(r+i)+j)=c11[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(r+i)+j)=c21[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(r+i)+j)=c12[i][j];
	for(i=1;i<=h;i++)
	for(j=1;j<=h;j++)
	*(*(r+i)+j)=c22[i][j];
} 
int main()
{
	int i,j,k,n; 
	LARGE_INTEGER t1,t2,f;
	c=cc;
	srand(time(0));
	for(i=1;i<=1000;i++)
		for(j=1;j<=1000;j++)
			a[i][j]=(rand()%101)-50;
	srand(time(0));
	for(i=1;i<=1000;i++)
		for(j=1;j<=1000;j++)			
			b[i][j]=(rand()%101)-50;
	QueryPerformanceFrequency(&f);
    
    
	
	n=50;
    printf("Î¬Êı50£º\n");
	QueryPerformanceCounter(&t1);
	for(i=1;i<=n;i++)
    	for(j=1;j<=n;j++)
    		{
    			*(*(c+i)+j)=0;
    			for(k=1;k<=n;k++)
    				*(*(c+i)+j)+=a[i][k]*b[k][j];
    		}
	QueryPerformanceCounter(&t2);
    printf("ÆÓËØËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
	QueryPerformanceFrequency(&f);
    QueryPerformanceCounter(&t1);
	strassen(n,a,b,c);
	QueryPerformanceCounter(&t2);
    printf("strassenËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
    printf("\n");
	
	
	n=100;
	printf("Î¬Êı100£º\n");
    QueryPerformanceCounter(&t1);
    for(i=1;i<=n;i++)
    	for(j=1;j<=n;j++)
    		{
    			*(*(c+i)+j)=0;
    			for(k=1;k<=n;k++)
    				*(*(c+i)+j)+=a[i][k]*b[k][j];
    		}
	QueryPerformanceCounter(&t2);
    printf("ÆÓËØËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
    QueryPerformanceCounter(&t1);
	strassen(n,a,b,c);
	 QueryPerformanceCounter(&t2);
    printf("strassenËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
	printf("\n");
	
	
	n=200;
 	printf("Î¬Êı200£º\n");
    QueryPerformanceCounter(&t1);
    for(i=1;i<=n;i++)
    	for(j=1;j<=n;j++)
    		{
    			*(*(c+i)+j)=0;
    			for(k=1;k<=n;k++)
    				*(*(c+i)+j)+=a[i][k]*b[k][j];
    		}
	QueryPerformanceCounter(&t2);
    printf("ÆÓËØËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
    QueryPerformanceCounter(&t1);
	strassen(n,a,b,c);//strassenËã·¨
	 QueryPerformanceCounter(&t2);
    printf("strassenËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
	printf("\n");
	
	
	n=500;
	printf("Î¬Êı500£º\n");
    QueryPerformanceCounter(&t1);
    for(i=1;i<=n;i++)
    	for(j=1;j<=n;j++)
    		{
    			*(*(c+i)+j)=0;
    			for(k=1;k<=n;k++)
    				*(*(c+i)+j)+=a[i][k]*b[k][j];
    		}
	QueryPerformanceCounter(&t2);
    printf("ÆÓËØËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
    QueryPerformanceCounter(&t1);
	strassen(n,a,b,c);
	QueryPerformanceCounter(&t2);
    printf("strassenËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
	printf("\n");

	
	n=1000;
   	printf("Î¬Êı1000£º\n"); 
   	QueryPerformanceCounter(&t1);
    for(i=1;i<=n;i++)
    	for(j=1;j<=n;j++)
    		{
    			*(*(c+i)+j)=0;
    			for(k=1;k<=n;k++)
    				*(*(c+i)+j)+=a[i][k]*b[k][j];
    		}
	QueryPerformanceCounter(&t2);
    printf("ÆÓËØËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
    QueryPerformanceCounter(&t1);
	strassen(n,a,b,c);
	 QueryPerformanceCounter(&t2);
    printf("strassenËã·¨:%f\n",(t2.QuadPart - t1.QuadPart)*1.0/f.QuadPart);
	printf("\n");
	return 0;
} 
