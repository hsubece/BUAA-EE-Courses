#include<stdio.h>
#include<string.h>

/*
稳定性： 不稳定 
时间代价：  比较次数：O(n2)  
			交换次数：n-1  
			总时间代价：O(n2)
空间代价：O(1)
注：此处仅考虑辅助空间
*/

void Select_Sort(int *x,int n);

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Select_Sort(a,n);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	return 0;
}

void Select_Sort(int *x,int n)
{
	int sign,tmp;
	for(int i=0;i<n-1;i++)
	{
		sign=i;
		for(int j=i+1;j<n;j++)
		{
			if(x[j]>x[sign])
			{
				sign=j;
			}
		}
		tmp=x[i];
		x[i]=x[sign];
		x[sign]=tmp;
	}
}
/*
20 1 38 356 98 -102 126 46 65 -9 100 0 21 2 90 8 18 12 78 16 189 23
*/