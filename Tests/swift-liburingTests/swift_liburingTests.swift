
import CLiburing
import Testing

@Test
func example() {
    print("\(io_uring_major_version()).\(io_uring_minor_version())")
}
