
import CLiburing
import SwiftGlibc

public final class IOURing {
    public struct Params {
        public var _params:io_uring_params

        @inlinable
        public init() {
            _params = io_uring_params()
        }
    }

    @usableFromInline
    var ring = io_uring()

    @inlinable
    public init(
        entries: UInt32,
        params: inout Params
    ) throws(IOURingError) {
        let rc = io_uring_queue_init_params(entries, &ring, &params._params)
        if rc < 0 {
            throw .sys(rc)
        }
    }

    deinit {
        io_uring_queue_exit(&ring)
    }
}

// MARK: Submission
extension IOURing {
    @discardableResult
    @inlinable
    public func getSQE() -> UnsafeMutablePointer<io_uring_sqe>? {
        io_uring_get_sqe(&ring)
    }

    @discardableResult
    @inlinable
    public func submit() throws(IOURingError) -> Int32 {
        let rc = io_uring_submit(&ring)
        if rc < 0 {
            throw .sys(rc)
        }
        return rc 
    }

    @inlinable
    public func submitAndWait(_ n: UInt32) throws(IOURingError) {
        let rc = io_uring_submit_and_wait(&ring, n)
        if rc < 0 {
            throw .sys(rc)
        }
    }
}

// MARK: Completion
extension IOURing {
    @inlinable
    public func waitCQE() throws(IOURingError) -> UnsafeMutablePointer<io_uring_cqe> {
        var cqePtr:UnsafeMutablePointer<io_uring_cqe>? = nil
        let rc = io_uring_wait_cqe(&ring, &cqePtr)
        if rc < 0 {
            throw .sys(rc)
        }
        return cqePtr!
    }

    @inlinable
    public func peekCQE() throws(IOURingError) -> UnsafeMutablePointer<io_uring_cqe>? {
        var cqePtr: UnsafeMutablePointer<io_uring_cqe>? = nil
        let rc = io_uring_peek_cqe(&ring, &cqePtr)
        if rc < 0 {
            throw .sys(rc)
        }
        return cqePtr
    }

    @inlinable
    public func cqeSeen(_ cqe: UnsafeMutablePointer<io_uring_cqe>) {
        io_uring_cqe_seen(&ring, cqe)
    }
}

// MARK: Prep
extension IOURing {
    @inlinable
    public func prepNOP(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        userData: UInt64 = 0
    ) {
        io_uring_prep_nop(sqe)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepREADV(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        fd: Int32,
        iov: UnsafePointer<iovec>,
        iovcnt: Int,
        offset: UInt64 = 0,
        userData: UInt64 = 0
    ) {
        io_uring_prep_readv(sqe, fd, iov, UInt32(iovcnt), offset)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepWRITEV(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        fd: Int32,
        iov: UnsafePointer<iovec>,
        iovcnt: Int,
        offset: UInt64 = 0,
        userData: UInt64 = 0
    ) {
        io_uring_prep_writev(sqe, fd, iov, UInt32(iovcnt), offset)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepTIMEOUT(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        ts: UnsafeMutablePointer<__kernel_timespec>,
        count: UInt32 = 0,
        flags: UInt32 = 0,
        userData: UInt64 = 0
    ) {
        io_uring_prep_timeout(sqe, ts, count, flags)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepACCEPT(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        fd: Int32,
        addr: UnsafeMutablePointer<sockaddr>?,
        addrlen: UnsafeMutablePointer<socklen_t>?,
        flags: Int32,
        userData: UInt64 = 0
    ) {
        io_uring_prep_accept(sqe, fd, addr, addrlen, flags)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepRECV(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        fd: Int32,
        buf: UnsafeMutableRawPointer,
        len: Int,
        flags: Int32,
        userData: UInt64 = 0
    ) {
        io_uring_prep_recv(sqe, fd, buf, len, flags)
        sqe.pointee.user_data = userData
    }

    @inlinable
    public func prepSEND(
        _ sqe: UnsafeMutablePointer<io_uring_sqe>,
        fd: Int32,
        buf: UnsafeRawPointer,
        len: Int,
        flags: Int32,
        userData: UInt64 = 0
    ) {
        io_uring_prep_send(sqe, fd, buf, len, flags)
        sqe.pointee.user_data = userData
    }
}

// MARK: IOURingError
public enum IOURingError: Error, CustomStringConvertible {
    case sys(Int32)

    @inlinable
    public var description: String {
        switch self {
        case .sys(let negErr): "liburing call failed: \(String(cString: strerror(-negErr))) (\(negErr))"
        }
    }
}