#include<stdio.h>
#include<string.h>
#include<stdlib.h>

/*
稳定性： 不稳定 
最差情况： 时间代价：O(n2)  	空间代价：O(n)
最佳情况： 时间代价：O(nlog2n)  空间代价：O(log2n)
平均情况： 时间代价：O(nlog2n)	空间代价：O(log2n)
*/
void Quick_Sort(int *x,int n);
void Quick_Adjust(int *x,int left,int right);
void swap(int *a,int *b)
{
	int tmp=*a;
	*a=*b;
	*b=tmp;
}
int compare(const void *a,const void *b)
{
	return *(int*)a-*(int*)b;
}

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Quick_Sort(a,n);
	qsort(a,n,sizeof(int),compare);
	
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
		while(++i)
			if(x[i]>=x[left] || i==right) break;
		while(--j)
			if(x[j]<=x[left] || j==left) break;
		if(i<j)
			swap(x+i,x+j);
	}
	swap(x+j,x+left);
	
	Quick_Adjust(x,left,j-1);
	Quick_Adjust(x,j+1,right);
}

void Quick_Sort(int *x,int n)
{
	Quick_Adjust(x,0,n-1);
}