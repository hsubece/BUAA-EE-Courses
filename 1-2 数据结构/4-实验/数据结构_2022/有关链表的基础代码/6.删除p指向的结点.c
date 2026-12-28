#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

//这个函数中
//p的直接前驱结点直接给出为r
Productptr DeleteOneEasy(Productptr list,Productptr r,Productptr p);

//这个函数中
//p的直接前驱结点r需要自己找出
Productptr DeleteOneAdvanced(Productptr list,Productptr p);

int main()
{
	
	return 0;
}

Productptr DeleteOneEasy(Productptr list,Productptr r,Productptr p)
{
	if(p==list)
	{
		list=list->link;
	}
	else
	{
		r->link=p->link;
	}
	
	free(p);
	return list;
}

Productptr DeleteOneAdvanced(Productptr list,Productptr p)
{
	Productptr r;
	if(p==list)
	{
		list=list->link;
		free(p);
	}
	else
	{
		/*
		**寻找p结点的直接前驱
		**这里写r-link!=NULL是为了防止p不指向这个链表
		*/
		for(r=list;r->link!=p&&r->link!=NULL;r=r->link)
			;
		r->link=p->link;
		free(p);
	}
	
	return list;
}