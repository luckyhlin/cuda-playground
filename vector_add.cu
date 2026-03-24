#include <cuda_runtime.h>
#include <iostream>
#include <cstdlib>
#include <random>

using namespace std;

__global__ void vector_add(float *A, float *B, float *C, int vecLength) {
    int workIdx = threadIdx.x + blockIdx.x * blockDim.x;

    if (workIdx < vecLength)
        C[workIdx] = A[workIdx] + B[workIdx];
}

int main() {
    float *A, *B, *C;
    const int size = 102400;
    // A = (float *)malloc(size * sizeof(float));
    // B = (float *)malloc(size * sizeof(float));
    // C = (float *)malloc(size * sizeof(float));
    cudaMallocManaged(&A, size * sizeof(float));
    cudaMallocManaged(&B, size * sizeof(float));
    cudaMallocManaged(&C, size * sizeof(float));

    random_device rd;
    mt19937 gen(rd());
    uniform_real_distribution<float> dist(0.0f, 1.0f);

    for (auto i = 0; i < size; i ++) {
        A[i] = dist(gen);
        B[i] = dist(gen);
    }

    int threads = 1024;
    int blocks = (size + threads - 1) / threads;
    vector_add<<<blocks, threads>>>(A, B, C, size);
    cudaDeviceSynchronize();

    for (auto i = 0; i < 5; i ++) {
        cout << A[size - 1 - i] << ' ' << B[size - 1 - i] << ' ' << C[size - 1 - i] << endl;
    }

    cudaFree(A);
    cudaFree(B);
    cudaFree(C);

    return 0;
}