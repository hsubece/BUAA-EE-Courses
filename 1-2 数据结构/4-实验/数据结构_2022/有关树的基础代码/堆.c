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
#include<stdlib.h>

typedef struct TREE
{
	int data;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

int Treenum,a[100],n;
BTptr tree;

void Heap_Insert(int data);
int  Heap_Delete(int data);//可以返回是否删除成功

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		Heap_Insert(a[i]);
	}
	
	for(int i=1;i<=Treenum;i++)
	{
		printf("%d ",tree[i].data);
	}
	printf("\n%d\n",Treenum);
	
	int a=Heap_Delete(15);
	for(int i=1;i<=Treenum;i++)
	{
		printf("%d ",tree[i].data);
	}
	printf("\n%d %d",Treenum,a);
	return 0;
}

void Heap_Insert(int data)
{
	Treenum++;
	tree=(BTptr)realloc(tree,(Treenum+1)*sizeof(BT));//注意这个地方呀！！sizeof
	tree[Treenum].data=data;
	int i=Treenum;
	while(i>1 && tree[i].data>tree[i/2].data)
	{
		BT tmp=tree[i];
		tree[i]=tree[i/2];
		tree[i/2]=tmp;
		i/=2;//记得除以2啊
	}
}

int Heap_Delete(int data)
{
	if(Treenum==0) return 0;//堆是空的,那么返回0
	int j=0;
	for(int i=1;i<=Treenum;i++)
	{
		if(tree[i].data==data) j=i;
	}
	if(j==0) return 0;//如果没找到,那么返回0
	
	tree[j]=tree[Treenum--];
	tree=(BTptr)realloc(tree,(Treenum+1)*sizeof(BT));
	while(2*j<=Treenum)
	{
		if(2*j+1<=Treenum)
		{
			BT tmp;
			if(tree[2*j].data<tree[j].data && tree[2*j+1].data<tree[j].data) break;
			else if(tree[2*j].data>tree[j].data && tree[2*j+1].data<tree[j].data)
			{
				tmp=tree[2*j];
				tree[2*j]=tree[j];
				tree[j]=tmp;
				j=j*2;
			}
			else if(tree[2*j].data<tree[j].data && tree[2*j+1].data>tree[j].data)
			{
				tmp=tree[2*j+1];
				tree[2*j+1]=tree[j];
				tree[j]=tmp;
				j=j*2+1;
			}
			else
			{
				if(tree[2*j].data<tree[2*j+1].data)
				{
					tmp=tree[2*j+1];
					tree[2*j+1]=tree[j];
					tree[j]=tmp;
					j=j*2+1;
				}
				else
				{
					tmp=tree[2*j];
					tree[2*j]=tree[j];
					tree[j]=tmp;
					j=j*2;
				}
			}
		}
		else
		{
			if(tree[2*j].data<tree[j].data) break;
			BT tmp=tree[2*j];
			tree[2*j]=tree[j];
			tree[j]=tmp;
			j*=2;
		}
	}
	return 1;
}