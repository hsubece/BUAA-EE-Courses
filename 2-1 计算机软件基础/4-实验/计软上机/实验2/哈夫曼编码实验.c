#include<stdio.h>
#include<stdlib.h>
typedef struct node{
	char c;
	double q;
	int flag;
	int code;
	struct node *left;
	struct node *right;
	struct node *parent;
}Htree;
double q[7]={0.25,0.1,0.12,0.2,0.15,0.07,0.11};
int main()
{
	int code[10];
	int i,j,k;
	double min_1,min_2;
	int leaf1,leaf2;
	Htree *hnum[13], *Btree;
	for(i=0;i<7;i++)
	{
		hnum[i]=(Htree *)malloc(sizeof(Htree));
		hnum[i]->left=NULL;
		hnum[i]->right=NULL;
		hnum[i]->c='a'+i;
		hnum[i]->q=q[i];
		hnum[i]->flag=1;
	}	 
	for(j=0;j<6;j++)
	{
		min_1=1,min_2=1;	
		for(i=0;i<7+j;i++)
		{
			if(hnum[i]->flag==1 && hnum[i]->q<min_1)
			{
				min_1=hnum[i]->q;
				leaf1=i;
			}
		}
		hnum[leaf1]->flag=0;	
		for(i=0;i<7+j;i++)
		{
			if(hnum[i]->flag==1 && hnum[i]->q<min_2)
			{
				min_2=hnum[i]->q;
				leaf2=i;
			}
		}
		hnum[leaf2]->flag=0;
		//构建新节点，生成新表A 
		hnum[7+j]=(Htree *)malloc(sizeof(Htree));
	    hnum[7+j]->q=hnum[leaf1]->q+hnum[leaf2]->q;
		hnum[7+j]->c='0';
		hnum[7+j]->flag=1;
		hnum[7+j]->left=(Htree *)malloc(sizeof(Htree));
		hnum[7+j]->left=hnum[leaf1];
		hnum[leaf1]->code=0;
		hnum[leaf1]->parent=hnum[7+j];
		hnum[7+j]->right=(Htree *)malloc(sizeof(Htree));
		hnum[7+j]->right=hnum[leaf2];
		hnum[leaf2]->code=1;
		hnum[leaf2]->parent=hnum[7+j];
	}	
	Btree=(Htree *)malloc(sizeof(Htree));
	for(i=0;i<7;i++)
	{
		Btree=hnum[i];
		printf("%c ",Btree->c);
		j=0;
		while(Btree->parent->q!=1.0)
		{
			code[j++]=Btree->code;
			Btree=Btree->parent;
		}
		code[j++]=Btree->code;
		for(k=0;k<j;k++)
			printf("%d",code[j-k-1]);
		printf("\n");
	}
	return 0;
}

