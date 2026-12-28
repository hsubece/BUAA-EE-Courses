#include<stdio.h>
#include<stdlib.h>

typedef struct TREE
{
	int data;
	int depth;
	struct TREE *lchild,*rchild;
}*BTptr,BT;

int a[100],n;
BTptr root=NULL;

void BST_Insert(int data);
void DLRorder(BTptr root);
int Tree_Depth(BTptr root);
void Knot_Depth(BTptr root,int num);

int main()
{
	scanf("%d",&n);
	for(int i=0;i<n;i++)
	{
		scanf("%d",&a[i]);
		BST_Insert(a[i]);
	}
	Knot_Depth(root,0);
	DLRorder(root);
	int depth=Tree_Depth(root);
	printf("%d ",depth);
	return 0;
}

void Knot_Depth(BTptr root,int num)
{
	if(root!=NULL)
	{
		root->depth=++num;
		Knot_Depth(root->lchild,num);
		Knot_Depth(root->rchild,num);
	}
}

int Tree_Depth(BTptr root)
{
	int ans=0,lans,rans;
	if(root!=NULL)
	{
		lans=Tree_Depth(root->lchild);
		rans=Tree_Depth(root->rchild);
		ans=1+(lans>rans?lans:rans);
	}
	return ans;
}

void DLRorder(BTptr root)
{
	if(root!=NULL)
	{
		printf("%d %d\n",root->data,root->depth);
		DLRorder(root->lchild);
		DLRorder(root->rchild);
	}
}

void BST_Insert(int data)
{
	BTptr p,q;
	p=(BTptr)malloc(sizeof(BT));
	p->data=data; p->lchild=NULL; p->rchild=NULL;
	if(root==NULL)
	{
		root=p;
		return ;
	}
	q=root;
	while(1)
	{
		if(q->data>data)
		{
			if(q->lchild==NULL)
			{
				q->lchild=p;
				break;
			}
			else q=q->lchild;
		}
		else if(q->data<data)
		{
			if(q->rchild==NULL)
			{
				q->rchild=p;
				break;
			}
			else q=q->rchild;
		}
		else
		{
			//do sth.
		}
	}
}