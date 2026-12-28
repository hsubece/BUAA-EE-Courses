#include <stdio.h>
#include <stdlib.h>

// 定义哈夫曼树的节点结构体
struct TreeNode {
    char character;
    float frequency;
    struct TreeNode* left;
    struct TreeNode* right;
};


// 创建哈夫曼树节点
struct TreeNode* createNode(char character, float frequency) {
    struct TreeNode* newNode = (struct TreeNode*)malloc(sizeof(struct TreeNode));
    newNode->character = character;
    newNode->frequency = frequency;
    newNode->left = NULL;
    newNode->right = NULL;
    return newNode;
}

// 交换两个节点的位置
void swapNodes(struct TreeNode** node1, struct TreeNode** node2) {
    struct TreeNode* temp = *node1;
    *node1 = *node2;
    *node2 = temp;
}

// 对节点数组进行排序（按照频率从小到大）
void sortNodes(struct TreeNode** nodes, int size) {
    int i, j;
    for (i = 0; i < size - 1; i++) {
        for (j = 0; j < size - i - 1; j++) {
            if (nodes[j]->frequency > nodes[j + 1]->frequency) {
                swapNodes(&nodes[j], &nodes[j + 1]);
            }
        }
    }
}

// 构建哈夫曼树
struct TreeNode* buildHuffmanTree(char characters[], float frequencies[], int size) {
    struct TreeNode** nodes = (struct TreeNode**)malloc(size * sizeof(struct TreeNode*));
    int i, j;
    for (i = 0; i < size; i++) {
        nodes[i] = createNode(characters[i], frequencies[i]);
    }

    while (size > 1) {
        sortNodes(nodes, size);

        struct TreeNode* newNode = createNode('$', nodes[0]->frequency + nodes[1]->frequency);
        newNode->left = nodes[0];
        newNode->right = nodes[1];

        nodes[0] = newNode;
        for (j = 1; j < size - 1; j++) {
            nodes[j] = nodes[j + 1];
        }
        size--;
    }

    return nodes[0];
}

// 打印哈夫曼编码
void printHuffmanCodes(struct TreeNode* root, int code[], int top) {
    if (root->left) {
        code[top] = 0;
        printHuffmanCodes(root->left, code, top + 1);
    }

    if (root->right) {
        code[top] = 1;
        printHuffmanCodes(root->right, code, top + 1);
    }

    if (!(root->left || root->right)) {
        printf("字母: %c, 编码: ", root->character);
        int i=0;
        for(i = 0; i < top; i++) {
            printf("%d", code[i]);
        }
        printf("\n");
    }
}

int main() {
    char characters[] = {'a', 'b', 'c', 'd', 'e', 'f', 'g'};
    float frequencies[] = {0.25, 0.1, 0.12, 0.2, 0.15, 0.07, 0.11};
    int size = sizeof(characters) / sizeof(characters[0]);

    struct TreeNode* root = buildHuffmanTree(characters, frequencies, size);

    int code[size];
    int top = 0;

    printf("哈夫曼编码:\n");
    printHuffmanCodes(root, code, top);
    system("pause");
    return 0;
}
