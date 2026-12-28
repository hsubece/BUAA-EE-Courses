#include<stdio.h>
#include<stdlib.h>
#include<string.h>

#define VMAX 100

typedef struct edge
{
	int eno;
	int weight;
	int adjvex;
	struct edge *next;
}ELink;
typedef struct ver
{
	int vertex;
	ELink *link;
}VLink;

void Create_Graph(VLink *graph,int n);
ELink *Insert_Graph(ELink *head,int aver,int eno,int weight);
void DFS_Travel(VLink *graph,int n);
void DFS(VLink *graph,int i);
void eDFS_Travel(VLink *graph,int v0,int v1);
void Print_Path(void);

VLink G[VMAX];
int visited[VMAX],EN,VN;
int path[VMAX],pathindex;

int main()
{
	scanf("%d%d",&VN,&EN);
	Create_Graph(G,EN);
	
	//DFS_Travel(G,VN);
	memset(visited,0,VMAX*sizeof(int));
	eDFS_Travel(G,1,VN);
	return 0;
}

void eDFS_Travel(VLink *graph,int v0,int v1)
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
			eDFS_Travel(graph,p->adjvex,v1);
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

void DFS_Travel(VLink *graph,int n)
{
	for(int i=1;i<=n;i++)
		if(!visited[i])
			DFS(graph,i);
}

void DFS(VLink *graph,int i)
{
	printf("%d ",graph[i].vertex);
	visited[i]=1;
	for(ELink *p=graph[i].link;p!=NULL;p=p->next)
		if(!visited[p->adjvex])
			DFS(graph,p->adjvex);
}

void Create_Graph(VLink *graph,int n)
{
	int v1,v2,eno,weight;
	for(int i=1;i<=n;i++)
	{
		scanf("%d%d%d%d",&eno,&v1,&v2,&weight);
		graph[v1].vertex=v1;
		graph[v2].vertex=v2;
		graph[v1].link=Insert_Graph(graph[v1].link,v2,eno,weight);
		graph[v2].link=Insert_Graph(graph[v2].link,v1,eno,weight);
	}
}

ELink *Insert_Graph(ELink *head,int aver,int eno,int weight)
{
	ELink *e,*p=head;
	e=(ELink*)malloc(sizeof(ELink));
	e->eno=eno; e->weight=weight; e->adjvex=aver; e->next=NULL;
	
	if(head==NULL)
		return e;
	while(p->next!=NULL)
		p=p->next;
	p->next=e;
	return head;
}