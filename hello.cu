#include "cuda_runtime.h"
#include "device_launch_parameters.h"

#include <stdio.h>

__global__ void vectorAdd(int* a, int* b, int* c) {
    int i = threadIdx.x;
    c[i] = a[i] + b[i];

    return;
}

int main() {
    int a[] = { 1,2,3 };
    int b[] = { 4,5,6 };
    int c[sizeof(a) / sizeof(int)] = { 0 };

    // create pointers into the GPU
    int *cudaA = 0;
    int *cudaB = 0;
    int *cudaC = 0;

    // allocate memory in the gpu
    cudaMalloc(&cudaA, sizeof(a));
    cudaMalloc(&cudaB, sizeof(b));
    cudaMalloc(&cudaC, sizeof(c));

    // copy the vectors into the GPU
    cudaMemcpy(cudaA, a, sizeof(a), cudaMemcpyHostToDevice);
    cudaMemcpy(cudaB, b, sizeof(b), cudaMemcpyHostToDevice);

    vectorAdd<<<1, 3>>>(cudaA, cudaB, cudaC);

    cudaError_t err = cudaGetLastError();
    if (err != cudaSuccess) {
        printf("Kernel launch error: %s\n", cudaGetErrorString(err));
        return 1;
    }

    err = cudaDeviceSynchronize();
    if (err != cudaSuccess) {
        printf("Kernel execution error: %s\n", cudaGetErrorString(err));
        return 1;
    }

    err = cudaMemcpy(c, cudaC, sizeof(c), cudaMemcpyDeviceToHost);
    if (err != cudaSuccess) {
        printf("Copy error: %s\n", cudaGetErrorString(err));
        return 1;
    }

    cudaMemcpy(c, cudaC, sizeof(c), cudaMemcpyDeviceToHost);

    for (int i = 0; i < sizeof(c) / sizeof(int); i++) {
        printf("%d + %d = %d\n", a[i], b[i], c[i]);
    }

    return 0;
}