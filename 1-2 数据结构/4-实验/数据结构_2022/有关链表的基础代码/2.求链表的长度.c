#include<stdio.h>
#include<stdlib.h>

typedef struct PRODUCT
{
	int price;
	struct PRODUCT *link;
}*Productptr,Product;

int Length_Link(Productptr list);

int main()
{
	
	return 0;
}

int Length_Link(Productptr list)
{
	Productptr p=list;
	int ans;
	
	for(ans=0;p!=NULL;ans++)
	{
		p=p->link;
	}
	return ans;
}