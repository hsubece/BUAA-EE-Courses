#include<stdio.h>
#include<string.h>

/*
选择排序的优化	

稳定性： 不稳定 
时间代价： O(nlog2n) 
空间代价： O(1)
注：此处仅考虑辅助空间
*/

void Heap_Sort(int *x,int n);
void Heap_Adjust(int *x,int k,int n);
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

void Heap_Sort(int *x,int n)
{
	for(int j=n/2;j>=1;j--)
	{
		Heap_Adjust(x,j,n);
	}
	for(int i=2;i<=n;i++)
	{
		swap(x+1,x+n-i+2);
		Heap_Adjust(x,1,n-i+1);
	}
}

void Heap_Adjust(int *x,int k,int n)
{
	int kk;
	while(2*k<=n)
	{
		/*
		if(2*k+1<=n)
		{
			if(x[k]>x[2*k] && x[k]>x[2*k+1]) break;
			else if(x[k]<x[2*k] && x[k]>x[2*k+1])
			{
				swap(x+k,x+2*k);
				k*=2;
			}
			else if(x[k]>x[2*k] && x[k]<x[2*k+1])
			{
				swap(x+k,x+2*k+1);
				k=2*k+1;
			}
			else
			{
				if(x[2*k]>x[2*k+1])
				{
					swap(x+k,x+2*k);
					k*=2;
				}
				else
				{
					swap(x+k,x+2*k+1);
					k=2*k+1;
				}
			}
		}
		else
		{
			if(x[k]<x[2*k])
			{
				swap(x+k,x+2*k);
				k*=2;
			}
			else break;
		}
		*/
		
		kk=2*k;
		if(kk+1<=n && x[kk]<x[kk+1])
			kk++;
		if(x[kk]>x[k])	
		{
			swap(x+k,x+kk);
			k=kk;
		}
		else break;
	}
}