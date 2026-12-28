#include<stdio.h>
#include<stdlib.h>

struct PRODUCT
{
	int price;
	struct PRODUCT *link;
};
typedef struct PRODUCT *Productptr;
typedef struct PRODUCT Product;

Productptr CreateList(int num);

int main()
{
	
	return 0;
}

Productptr CreateList(int num)
{
	Productptr list=NULL,p,q;
	for(int i=0;i<num;i++)
	{
		q=(Productptr)malloc(sizeof(Product));
		scanf("%d",&q->price);
		q->link=NULL;
		
		if(list==NULL)//貌似用i来判断也行
		{
			list=p=q;//这里把p放进来是有必要的
		}
		else
		{
			p->link=q;
		}
		
		p=q;
	}
	
	return list;
}