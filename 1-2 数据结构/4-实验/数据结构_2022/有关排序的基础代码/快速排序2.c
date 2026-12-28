#include<stdio.h>

void Quick_Sort(int *x,int n);
void Quick_Adjust(int *x,int left,int right);
void swap(int *a,int *b)
{
	int tmp=*a;
	*a=*b;
	*b=tmp;
}

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Quick_Sort(a,n);
	
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	return 0;
}

void Quick_Adjust(int *x,int left,int right)
{
	if(left>=right) return ;
	int i=left,j=right+1;
	while(i<j)
	{
		while(x[++i]<x[left] && i<right)	
			;
		while(x[--j]>x[left] && j>left)
			;
		if(i<j)
			swap(x+i,x+j);
	}
	swap(x+left,x+j);
	Quick_Adjust(x,left,j-1);
	Quick_Adjust(x,j+1,right);
}

void Quick_Sort(int *x,int n)
{
	Quick_Adjust(x,0,n-1);
}