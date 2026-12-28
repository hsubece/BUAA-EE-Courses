#include <stdio.h>
#include <time.h>

int main()
{
    unsigned long long int i;
    unsigned long long int n = 1000000000; // cycle index
    unsigned long long int ng = 1000000000;
    clock_t start, end;
    double c = 1.224566; // clock cycle per instruction
    double time_used, f;

    start = clock();
    for (i = 0; i < n; i++)
        ; // idle loop
    end = clock();

    time_used = ((double)(end - start)) / CLOCKS_PER_SEC; // running time
    f = n * c / time_used / ng;
    printf("running time:%f sec\n", time_used);
    printf("cpu_frequency:%f GHz\n", f);

    return 0;
}