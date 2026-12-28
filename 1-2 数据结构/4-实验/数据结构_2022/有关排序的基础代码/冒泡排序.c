#include<stdio.h>
#include<string.h>

/*
稳定性： 稳定 
时间代价：  最小时间代价为O(n),最佳情况下只运行第一轮循环  
			一般情况下为O(n2)
空间代价： O(1)
注：此处仅考虑辅助空间
*/

void Bubble_Sort1(int *x,int n);
void Bubble_Sort2(int *x,int n);
void swap(int *a,int *b);

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Bubble_Sort1(a,n);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	printf("\n");
	
	Bubble_Sort2(a,n);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	return 0;
}

void swap(int *a,int *b)
{
	int tmp=*a;
	*a=*b;
	*b=tmp;
}

void Bubble_Sort1(int *x,int n)
{
	int i,j,flag=0;
	for(i=n-1;i>0;i--)
	{
		for(j=0;j<=i-1;j++)
		{
			if(x[j]>x[j+1])
			{
				swap(&x[j],&x[j+1]);
				flag=1;
			}
		}
		if(flag) flag=0;
		else break;
	}
}

void Bubble_Sort2(int *x,int n)
{
	int i,j,flag=0;
	for(i=0;i<n-1;i++)
	{
		for(j=n-1;j>=i+1;j--)
		{
			if(x[j]>x[j-1])
			{
				swap(&x[j],&x[j-1]);
				flag=1;
			}
		}
		if(flag) flag=0;
		else break;
	}
}