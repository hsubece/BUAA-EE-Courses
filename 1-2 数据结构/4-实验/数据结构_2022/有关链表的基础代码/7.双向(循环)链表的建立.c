#include<stdio.h>
#include<stdlib.h>

//双向链表的建立
Productptr Create_DualList(int num);
//双向循环链表的建立
Productptr Create_Dual_Rotate_List(int num);

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *llink;
	struct PRODUCT *rlink;
	
}*Productptr,Product;

int main()
{
	
	return 0;
}

Productptr Create_DualList(int num)
{
	Productptr list==NULL,p,q;
	
	while(num--)
	{
		q=(Productptr)malloc(sizeof(Product));
		q->price=data; q->rlink=NULL;//scanf("%d",&q->price);
		
		if(list==NULL)
		{
			list=p=q;
		}
		else
		{
			p->rlink=q;
			q->llink=q;
		}
		p=q;
	}
	
	return list;
}

Productptr Create_Dual_Rotate_List(int num)
{
	Productptr list,p,q;
	
	list=(Productptr)malloc(sizeof(Product));
	scanf("%d",&list->price);
	list->rrlink=list; list->llink=list;
	
	for(int i=1;i<num;i++)
	{
		 p=(Productptr)malloc(sizeof(Product));
		 scanf("%d",&p->price);
		 
		 p->llink=list->llink; p->rlink=list;
		 list->llink->rlink=p;
		 list->llink=p;
	}
	return list;
}