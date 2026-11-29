#include <cstdint>
#include <iostream>

std::uint64_t compute_checksum(std::size_t count);

int main() {
    const auto result = compute_checksum(10000);
    std::cout << "Echse-Net distcc sample build OK. Checksum: " << result << "\n";
    return 0;
}
