#include<stdio.h>

void Shell_Sort(int *x,int n);
void shellsort(int *x,int gap,int n);

int main()
{
	int n;
	scanf("%d",&n);
	int a[100];
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
	}
	
	Shell_Sort(a,n);
	
	for(int i=0;i<n;i++)
	{
		printf("%d ",a[i]);
	}
	return 0;
}

void shellsort(int *x,int gap,int n)
{
	int num=n/gap+1,i,j;
	for(i=1;i<num;i++)
	{
		int tmp=x[i*gap];
		for(j=i-1;j>=0;j--)
		{
			if(x[j*gap]>tmp)
				x[(j+1)*gap]=x[j*gap];
			else break;
		}
		x[(j+1)*gap]=tmp;
	}
}

void Shell_Sort(int *x,int n)
{
	int gap;
	for(gap=n/2;gap>=1;gap/=2)
	{
		for(int i=0;i<gap;i++)
			shellsort(x+i,gap,n-i);
	}
}