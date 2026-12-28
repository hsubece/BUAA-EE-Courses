#include<stdio.h>
#include<ctype.h>

int m,n;
char format[23],s[105],rs[1005];
char ss[23];

int main()
{
	gets(format); gets(s);
	
	sscanf(format+1,"%d:%d",&m,&n);
	//printf("%d %d",m,n);
	sprintf(ss,"%%%d.%ds",n,m);
	printf("%s\n",ss);
	sprintf(rs,ss,s);
	for(int i=0;rs[i]!='\0';i++)
	{
		if(rs[i]==' ') rs[i]='#';
	}
	printf("%s",rs);
	return 0;
}
