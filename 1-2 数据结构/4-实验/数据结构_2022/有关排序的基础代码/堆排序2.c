#include<stdio.h>

void Heap_Sort(int *x,int n);
void Heap_Adjust(int *x,int j,int n);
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
	
	Heap_Sort(a-1,n);
	
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	return 0;
}

void Heap_Adjust(int *x,int j,int n)
{
	int jj;
	while(2*j<=n)
	{
		jj=j*2;
		if(jj+1<=n && x[jj]<x[jj+1])
			jj++;
		if(x[j]<x[jj])
		{
			swap(x+j,x+jj);
			j=jj;
		}
		else break;
	}
}

void Heap_Sort(int *x,int n)
{
	for(int i=n/2;i>=1;i--)
		Heap_Adjust(x,i,n);
	for(int i=n;i>=2;i--)
	{
		//swap(x+1,x+i);
		//Heap_Adjust(x,1,i-1);
	}
}