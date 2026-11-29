#include <cstdint>
#include <numeric>
#include <vector>

std::uint64_t compute_checksum(std::size_t count) {
    std::vector<std::uint64_t> values(count);
    std::iota(values.begin(), values.end(), 1ULL);
    std::uint64_t acc = 0;
    for (auto v : values) {
        acc += (v * v) ^ (v << 3);
    }
    return acc;
}
