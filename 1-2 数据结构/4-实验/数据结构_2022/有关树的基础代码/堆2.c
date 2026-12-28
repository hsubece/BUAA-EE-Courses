/*
堆是一种特殊类型的二叉树，具有以下两个性质:
1)每个节点的值大于（或小于）等于其每个子节点的值
2)该树完全平衡，其最后一层的叶子都处于最左侧的位置。
满足上面两个性质的是大顶堆（max heap）（或小顶堆min heap）

堆是一个完全平衡树, 可以通过数组来实现
//这里采用realloc,实时调整数组大小

堆元素的查找、插入和删除效率高(O(lg(n))),其主要应用:
1)可用来实现优先队列(Priority Queue)
2)可用来实现一种高效排序算法-堆排序(Heap Sort)
*/

#include<stdio.h>
#include<string.h>
#include<stdlib.h>

void Heap_Adjust_Top(int *x,int j,int n);
void Heap_Adjust_Bottom(int *x,int j,int n);
void swap(int *a,int *b)
{
	int tmp=*a;
	*a=*b;
	*b=tmp;
}
void Heap_Delete(int *x);
void Heap_Insert(int *x,int data);

int n,a[100];
int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
		scanf("%d",&a[i]);
	
	for(int i=n/2;i>=1;i--)
		Heap_Adjust_Top(a-1,i,n);
	
	Heap_Delete(a-1);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	printf("\n");
	
	int data;
	scanf("%d",&data);
	Heap_Insert(a-1,data);
	for(int i=0;i<n;i++)
		printf("%d ",a[i]);
	printf("\n");
	return 0;
}

void Heap_Insert(int *x,int data)
{
	x[++n]=data;
	Heap_Adjust_Bottom(x,n,n);
}

void Heap_Delete(int *x)
{
	x[1]=x[n--];
	Heap_Adjust_Top(x,1,n);
}

void Heap_Adjust_Bottom(int *x,int j,int n)
{
	int jj;
	while(j>1)
	{
		jj=j/2;
		if(x[j]>x[jj])
		{
			swap(x+jj,x+j);
			j=jj;
		}
		else break;
	}
}

void Heap_Adjust_Top(int *x,int j,int n)
{
	int jj;
	while(2*j<=n)
	{
		jj=2*j;
		if(jj+1<=n && x[jj+1]>x[jj])
			jj+=1;
		if(x[jj]>x[j])
		{
			swap(x+jj,x+j);
			j=jj;
		}
		else break;
	}
}
