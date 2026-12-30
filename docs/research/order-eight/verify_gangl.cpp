// SPDX-License-Identifier: Apache-2.0
#include <algorithm>
#include <array>
#include <chrono>
#include <cstdint>
#include <cstdlib>
#include <iostream>
#include <stdexcept>
#include <vector>

namespace {
constexpr int max_order = 8;
constexpr int max_cells = (max_order * (max_order + 1)) / 2;
constexpr std::array<std::size_t, max_order + 1> expected_full_counts =
    {1, 1, 2, 7, 42, 429, 7436, 218348, 10850216};
using Packed = __uint128_t;
using Grid = std::array<std::array<int, max_order + 1>, max_order + 1>;

int offset(int row, int col) {
    return 3 * ((row * (row - 1)) / 2 + col - 1);
}

Packed pack(const Grid& grid, int order) {
    Packed code = 0;
    for (int row = 1; row <= order; ++row) {
        for (int col = 1; col <= row; ++col) {
            const int value = grid[row][col];
            if (value < 1 || value > order) {
                throw std::logic_error("entry lies outside 1..order");
            }
            code |= static_cast<Packed>(value - 1) << offset(row, col);
        }
    }
    return code;
}

Grid evacuate(Grid grid, int order) {
    for (int end = order - 1; end > 0; --end) {
        for (int row = 1; row <= end; ++row) {
            for (int col = 1; col <= row; ++col) {
                int lower = grid[row + 1][col];
                int upper = grid[row + 1][col + 1];
                if (col > 1) {
                    lower = std::max(lower, grid[row - 1][col - 1]);
                }
                if (col < row) {
                    upper = std::min(upper, grid[row - 1][col]);
                }
                const int old_value = grid[row][col];
                if (old_value < lower || old_value > upper) {
                    throw std::logic_error("reflection interval excludes old value");
                }
                grid[row][col] = lower + upper - old_value;
            }
        }
    }
    return grid;
}

struct ArrayPair {
    Packed magog;
    Packed gogam;
};

void enumerate(Grid& grid, int order, int row, int col,
               std::vector<ArrayPair>& triangles) {
    if (row > order) {
        const Grid image = evacuate(grid, order);
        if (triangles.size() < 16 && evacuate(image, order) != grid) {
            throw std::logic_error("evacuation failed involution check");
        }
        triangles.push_back({pack(grid, order), pack(image, order)});
        return;
    }
    if (col > row) {
        enumerate(grid, order, row + 1, 1, triangles);
        return;
    }
    const int lower = col == 1 ? 1 : grid[row - 1][col - 1];
    const int upper = col == row ? col : std::min(col, grid[row - 1][col]);
    for (int value = lower; value <= upper; ++value) {
        grid[row][col] = value;
        enumerate(grid, order, row, col + 1, triangles);
    }
}

Packed cut(Packed triangle, const std::vector<int>& offsets) {
    Packed key = 0;
    for (const int shift : offsets) {
        key = (key << 3) | ((triangle >> shift) & 7);
    }
    return key;
}

std::size_t distinct(std::vector<Packed>& keys) {
    std::sort(keys.begin(), keys.end());
    return std::unique(keys.begin(), keys.end()) - keys.begin();
}

void verify(int order) {
    const auto start = std::chrono::steady_clock::now();
    std::vector<ArrayPair> triangles;
    triangles.reserve(expected_full_counts[order]);
    Grid grid{};
    enumerate(grid, order, 1, 1, triangles);
    if (triangles.size() != expected_full_counts[order]) {
        throw std::logic_error("enumeration does not match full Magog count");
    }
    std::cout << "n=" << order << " full=" << triangles.size()
              << " enumeration_seconds="
              << std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count()
              << std::endl;

    std::vector<Packed> keys(triangles.size());
    for (int l = 1; l <= order - 2; ++l) {
        for (int r = order - 1; r <= 2 * order - 3; ++r) {
            if (l + r >= 2 * order - 2 || r - l <= order - 3) {
                continue;
            }
            const int k = r + 2 - order;
            const int d = r - l;
            std::vector<int> left_offsets;
            std::vector<int> right_offsets;
            for (int row = 1; row <= order; ++row) {
                for (int col = 1; col <= row; ++col) {
                    if (row - col + 1 <= k && order + row + 1 - 2 * col <= d) {
                        left_offsets.push_back(offset(row, col));
                    }
                    if (col <= k && row - col < order - l - 1) {
                        right_offsets.push_back(offset(row, col));
                    }
                }
            }
            if (left_offsets.size() > max_cells || right_offsets.size() > max_cells) {
                throw std::logic_error("projection exceeds packed representation");
            }
            std::transform(triangles.begin(), triangles.end(), keys.begin(),
                           [&](ArrayPair a) { return cut(a.magog, left_offsets); });
            const std::size_t left_count = distinct(keys);
            std::transform(triangles.begin(), triangles.end(), keys.begin(),
                           [&](ArrayPair a) { return cut(a.gogam, right_offsets); });
            const std::size_t right_count = distinct(keys);
            std::cout << "n=" << order << " l=" << l << " r=" << r
                      << " magog=" << left_count << " gogam=" << right_count
                      << std::endl;
            if (left_count != right_count) {
                throw std::logic_error("frozen target inequality");
            }
        }
    }
    std::cout << "n=" << order << " complete_seconds="
              << std::chrono::duration<double>(std::chrono::steady_clock::now() - start).count()
              << std::endl;
}
}  // namespace

int main(int argc, char** argv) {
    const int order = argc == 2 ? std::atoi(argv[1]) : 0;
    if (order < 3 || order > max_order) {
        std::cerr << "usage: verify_gangl ORDER (3..8)\n";
        return EXIT_FAILURE;
    }
    try {
        verify(order);
    } catch (const std::logic_error& error) {
        std::cerr << error.what() << '\n';
        return EXIT_FAILURE;
    }
}
