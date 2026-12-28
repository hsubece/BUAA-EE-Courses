#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

Productptr Insert_SeqLink(Productptr list,int data);

int main()
{
	
	return 0;
}

//这个函数返回值是头指针list
Productptr Insert_SeqLink(Productptr list,int data)
{
	Productptr r,p,q;
	r=(Productptr)malloc(sizeof(Product));
	r->price=data; r->link=NULL;
	
	if(list==NULL)//这个链表为空链表
	{
		return r;
	}
	else
	{
		for(p=list;(data>p->price)&&(p!=NULL);q=p,p=p->link)
		/*
		**这里首先要判断p是不是空指针
		**其次还需要一个前指针以便插入
		*/
			;
		/*
		**这里还要判断r是不是要插入到最前面
		*/
		if(p==list)
		{
			r->link=list;
			return r;
		}
		else
		{
			r->link=q->link;
			q->link=r;
		}
	}
}