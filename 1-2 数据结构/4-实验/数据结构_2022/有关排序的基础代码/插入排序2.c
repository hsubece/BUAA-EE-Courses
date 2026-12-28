#include<stdio.h>
#include<string.h>
#include<stdlib.h>

void Insert_Sort(int *x,int n);

int main()
{
	int n,a[1000];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Insert_Sort(a,n);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	return 0;
}

void Insert_Sort(int *x,int n)
{
	int tmp;
	for(int i=1;i<n;i++)
	{
		int low=0,high=i-1,mid;
		while(low<=high)
		{
			mid=(low+high)/2;
			if(x[mid]<=x[i])
				low=mid+1;
			else
				high=mid-1;
		}
		tmp=x[i];
		for(int j=i-1;j>=low;j--)
			x[j+1]=x[j];
		x[low]=tmp;
	}
}