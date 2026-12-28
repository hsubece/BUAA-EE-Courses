#include<stdio.h>
#include<stdlib.h>

#define VMAX 100

typedef struct edge
{
	int eno;
	int adjvex;
	int weight;
	struct edge *next;
}ELink;
typedef struct ver
{
	int vertex;
	ELink *link;
}VLink;

VLink G[VMAX];
int VN,EN,visited[VMAX];//VN是点的数量,EN是边的数量,visited是是否访问过标志位
int V0,V1;//表示起点终点
int path[VMAX],pathindex;

void Create_Graph(VLink *graph,int n);
ELink *Insert_Graph(ELink *head,int aver,int eno,int weight);
void eDFS(VLink *graph,int v0,int v1);
void Print_Path(void);

int main()
{
	scanf("%d%d",&VN,&EN);
	Create_Graph(G,EN);
	
	V0=1; V1=VN;
	eDFS(G,V0,V1);
	
	return 0;
}

void eDFS(VLink *graph,int v0,int v1)
{
	if(v0==v1)
	{
		Print_Path();
		path[pathindex--]=0;
		return ;
	}

	visited[v0]=1;
	for(ELink *p=graph[v0].link;p!=NULL;p=p->next)
	{
		if(!visited[p->adjvex])
		{
			path[pathindex++]=p->eno;
			eDFS(graph,p->adjvex,v1);
		}
	}
	visited[v0]=0;
	path[pathindex--]=0;
}

void Print_Path(void)
{
	for(int i=0;i<pathindex;i++)
		printf("%d ",path[i]);
	printf("\n");
}

void Create_Graph(VLink *graph,int n)
{
	int v1,v2,e,i;
	for(i=1;i<=n;++i)
	{
		scanf("%d%d%d",&e,&v1,&v2);
		graph[v1].link=Insert_Graph(graph[v1].link,v2,e,1);
		graph[v2].link=Insert_Graph(graph[v2].link,v1,e,1);
	}
}


ELink *Insert_Graph(ELink *head,int aver,int eno,int weight)
{
	ELink *e,*p=head;
	e=(ELink*)malloc(sizeof(ELink));
	e->weight=weight; e->adjvex=aver; e->next=NULL; e->eno=eno;
	
	if(head==NULL)
		return e;
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}
