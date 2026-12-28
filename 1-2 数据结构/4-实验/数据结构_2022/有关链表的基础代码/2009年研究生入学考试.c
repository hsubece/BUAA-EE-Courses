#include<stdio.h>

typedef struct PRODUCT 
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

Productptr Last_But_k(Productptr list,int k);

int main()
{
	
	return 0;
}

Productptr Lastone_But_k(Productptr list,int k)
{
	int i;
	Productptr p=NULL,q;
	
	/*
	**加个前提判断
	*/
	if(list!=NULL&&k>0)
	{
		p=list;
		for(i=0,q=list;i<k;i++,q=q->link)
		{
			if(q->link==NULL)
			{
				return NULL;
			}
		}
		while(q->link!=NULL)
		{
			p=p->link;
			q=q->link;
		}
	}
	
	return p;
}