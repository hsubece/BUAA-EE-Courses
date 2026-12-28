#include<stdio.h>
#include<stdlib.h>

/*
稳定性： 稳定 
时间代价： O(nlog2n) 最好、最坏及平均时间代价均为O(nlog2n)
空间代价： O(n)
Sort-Merge: 数据划分成多个子序列，子序列内采用QuickSort等算法排序
			最后依次Merge子序列，直到完成排序
			无需将数据整体加载至内存，可流式处理，因而适合超大规模数据的排序
*/

void Merge_Sort(int *x,int n);
void MSort(int *x,int *tmp,int left,int right);
void merge(int *x,int *tmp,int left,int leftend,int rightend);

int main()
{
	int n,a[100];
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	Merge_Sort(a,n);
	
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	
	return 0;
}

void merge(int *x,int *tmp,int left,int leftend,int rightend)
{
	int i=left,j=leftend+1,k=left;
	while(i<=leftend && j<=rightend)
	{
		if(x[i]<=x[j]) 
			tmp[k++]=x[i++];
		else
			tmp[k++]=x[j++];
	}
	while(j<=rightend)
		tmp[k++]=x[j++];
	while(i<=leftend)
		tmp[k++]=x[i++];
	
	//每一次都要复制回去
	for(int i=left;i<=rightend;i++)
		x[i]=tmp[i];
}

void MSort(int *x,int *tmp,int left,int right)
{
	if(left<right)
	{
		int center=(left+right)/2;
		MSort(x,tmp,left,center);
		MSort(x,tmp,center+1,right);
		merge(x,tmp,left,center,right);	
	}
}

void Merge_Sort(int *x,int n)
{
	int *tmp;
	tmp=(int*)malloc(sizeof(int)*n);
	if(tmp!=NULL)
	{
		MSort(x,tmp,0,n-1);
		free(tmp);
	}
}