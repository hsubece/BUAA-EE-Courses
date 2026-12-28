#include<stdio.h>
#include<stdlib.h>

typedef struct PERIOD
{
	int left;
	int right;
}Period;

int cmp_struct(const void* _a,const void* _b)
{
	Period *a=(Period*)_a;
	Period *b=(Period*)_b;
	return a->left>b->left?1:-1;
}

int main()
{
	int N;
	scanf("%d",&N);
	Period Space[N];
	for(int i=0;i<N;i++)
		scanf("%d%d",&Space[i].left,&Space[i].right);
	
	qsort(Space,N,sizeof(Period),cmp_struct);
	
	/*
	for(int i=0;i<N;i++)
		printf("%d %d\n",Space[i].left,Space[i].right);
	printf("\n");
	*/
	
	for(int i=0;i<N-1;i++)
	{
		if(Space[i].right==Space[i+1].left-1)
		{
			Space[i+1].left=Space[i].left;
			Space[i].left=-1;
		}
	}
	
	for(int i=0;i<N;i++)
	{
		if(Space[i].left==-1) continue;
		printf("%d %d\n",Space[i].left,Space[i].right);
	}
		
	return 0;
}