#include <stdio.h>
#include <stdint.h>

double c;

// 使用内联汇编读取时间戳计数器
uint64_t rdtsc()
{
    unsigned int lo, hi;
    __asm__ __volatile__(
        "rdtsc" : "=a"(lo), "=d"(hi));
    return ((uint64_t)hi << 32) | lo;
}

int main()
{
    uint64_t start, end;
    unsigned long long int i, n = 1000000000; // 10亿次循环

    start = rdtsc(); // 读取起始时间戳
    for (i = 0; i < n; i++)
        ;          // 空循环
    end = rdtsc(); // 读取结束时间戳
    c = ((double)(end - start)) / n;
    printf("所需时钟周期数: %llu\n", end - start);
    printf("每次循环所需的时钟周期数：%f\n", c);

    return 0;
}
