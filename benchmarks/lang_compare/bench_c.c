#include <stdint.h>
#include <stddef.h>

extern void* malloc(size_t);
extern void* realloc(void*, size_t);
extern void free(void*);

// 1. Pure scalar loop: Collatz total steps for 1..n
int32_t bench_collatz(int32_t n) {
    int32_t total = 0;
    for (int32_t i = 1; i <= n; ++i) {
        uint64_t x = (uint64_t)i;
        int32_t steps = 0;
        while (x != 1) {
            if ((x & 1) == 0) x >>= 1;
            else x = x * 3 + 1;
            steps += 1;
        }
        total += steps;
    }
    return total;
}

// 2. Sieve of Eratosthenes up to n (heap byte array)
int32_t bench_sieve(int32_t n) {
    uint8_t* is_comp = (uint8_t*)malloc((size_t)(n + 1));
    int32_t count = 0;
    for (int32_t i = 2; i <= n; ++i) {
        if (!is_comp[i]) {
            count += 1;
            if ((int64_t)i * (int64_t)i <= (int64_t)n) {
                for (int32_t j = i * i; j <= n; j += i) {
                    is_comp[j] = 1;
                }
            }
        }
    }
    free(is_comp);
    return count;
}

// 3. Dynamic array push + in-place heapsort + checksum
static void sift_down(int32_t* a, int32_t start, int32_t end) {
    int32_t root = start;
    while (root * 2 + 1 <= end) {
        int32_t child = root * 2 + 1;
        int32_t swap_idx = root;
        if (a[swap_idx] < a[child]) swap_idx = child;
        if (child + 1 <= end && a[swap_idx] < a[child + 1]) swap_idx = child + 1;
        if (swap_idx == root) return;
        int32_t tmp = a[root];
        a[root] = a[swap_idx];
        a[swap_idx] = tmp;
        root = swap_idx;
    }
}

int32_t bench_vec_sort(int32_t n) {
    int32_t cap = 8;
    int32_t len = 0;
    int32_t* data = (int32_t*)malloc((size_t)cap * sizeof(int32_t));
    uint32_t rng = 123456789u;
    for (int32_t i = 0; i < n; ++i) {
        rng = rng * 1664525u + 1013904223u;
        if (len == cap) {
            cap *= 2;
            data = (int32_t*)realloc(data, (size_t)cap * sizeof(int32_t));
        }
        data[len++] = (int32_t)(rng & 0xFFFFu);
    }
    for (int32_t start = (n - 2) / 2; start >= 0; --start) {
        sift_down(data, start, n - 1);
    }
    for (int32_t end = n - 1; end > 0; --end) {
        int32_t tmp = data[end];
        data[end] = data[0];
        data[0] = tmp;
        sift_down(data, 0, end - 1);
    }
    int32_t checksum = 0;
    for (int32_t i = 0; i < n; ++i) {
        checksum = (int32_t)((uint32_t)checksum * 31u + (uint32_t)data[i]);
    }
    free(data);
    return checksum;
}

// 4. Binary tree heap churn (depth d -> 2^(d+1)-1 nodes)
typedef struct Node {
    struct Node* left;
    struct Node* right;
    int32_t val;
} Node;

static Node* make_tree(int32_t depth, int32_t val) {
    Node* node = (Node*)malloc(sizeof(Node));
    node->val = val;
    if (depth > 0) {
        node->left = make_tree(depth - 1, val * 2);
        node->right = make_tree(depth - 1, val * 2 + 1);
    } else {
        node->left = NULL;
        node->right = NULL;
    }
    return node;
}

static int32_t sum_tree(const Node* node) {
    if (!node) return 0;
    return node->val + sum_tree(node->left) + sum_tree(node->right);
}

static void free_tree(Node* node) {
    if (!node) return;
    free_tree(node->left);
    free_tree(node->right);
    free(node);
}

int32_t bench_tree(int32_t depth) {
    Node* root = make_tree(depth, 1);
    int32_t s = sum_tree(root);
    free_tree(root);
    return s;
}
