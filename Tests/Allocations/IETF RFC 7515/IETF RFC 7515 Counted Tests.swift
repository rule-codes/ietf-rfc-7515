#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_7515
    import Testing

    extension Allocations {
        static let text = "eyJhbGciOiJFUzI1NiJ9.eyJpc3MiOiJqb2UifQ.c2ln"

        static let bytes: [Byte] = Array(Self.text.utf8).map(Byte.init(bitPattern:))

        static let json: IETF.RFC.`8259`.Object = ["alg": "ES256", "kid": "1"]

        static let part: [Byte] = Array(#"{"alg":"ES256"}"#.utf8).map(Byte.init(bitPattern:))

        @Test
        func `Header.init(_:) builds the members it reads`() throws {
            Self.record("IETF.RFC.`7515`.Header.init(_:understanding:)", expected: 3) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.Header(Self.part))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `Header.init(json:) keeps the names it has seen`() throws {
            Self.record("IETF.RFC.`7515`.Header.init(json:understanding:)", expected: 2) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.Header(json: Self.json))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `Header.init(algorithm:) keeps what it is given`() throws {
            Self.record("IETF.RFC.`7515`.Header.init(algorithm:keys:key:identifier:url:chain:thumbprint:thumbprintSHA256:type:content:critical:extensions:)", expected: 1) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.Header(algorithm: "ES256", identifier: "1"))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `Header.json builds its members`() throws {
            let header = try IETF.RFC.`7515`.Header(algorithm: "ES256", identifier: "1")
            Self.record("IETF.RFC.`7515`.Header.json", expected: 1) {
                Benchmark.consume(header.json)
            }
        }

        @Test
        func `Header.bytes writes its members`() throws {
            let header = try IETF.RFC.`7515`.Header(algorithm: "ES256", identifier: "1")
            Self.record("IETF.RFC.`7515`.Header.bytes", expected: 3) {
                Benchmark.consume(header.bytes)
            }
        }

        @Test
        func `JWS.init(_:) builds the parts it reads`() throws {
            Self.record("IETF.RFC.`7515`.JWS.init(_:understanding:)", expected: 10) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.JWS(Self.text))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWS.init(ascii:) builds the parts it reads`() throws {
            Self.record("IETF.RFC.`7515`.JWS.init(ascii:)", expected: 9) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.JWS(ascii: Self.bytes))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWS.init(ascii:understanding:) builds the parts it reads`() throws {
            Self.record("IETF.RFC.`7515`.JWS.init(ascii:understanding:)", expected: 9) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.JWS(ascii: Self.bytes, understanding: []))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWS.init(header:) reads the header and encodes both parts`() throws {
            Self.record("IETF.RFC.`7515`.JWS.init(header:payload:signature:understanding:)", expected: 5) {
                do throws(IETF.RFC.`7515`.Error) {
                    Benchmark.consume(try IETF.RFC.`7515`.JWS(header: Self.part, payload: Self.part, understanding: []))
                } catch {
                    Issue.record("the counted call is refused")
                }
            }
        }

        @Test
        func `JWS.init(header:) writes the header and encodes both parts`() throws {
            let header = try IETF.RFC.`7515`.Header(algorithm: "ES256", identifier: "1")
            Self.record("IETF.RFC.`7515`.JWS.init(header:payload:signature:)", expected: 5) {
                Benchmark.consume(IETF.RFC.`7515`.JWS(header: header, payload: Self.part))
            }
        }

        @Test
        func `JWS.signingInput is one array`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.signingInput", expected: 1) {
                Benchmark.consume(jws.signingInput)
            }
        }

        @Test
        func `JWS.signed(_:) keeps the signature`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.signed(_:)", expected: 0) {
                Benchmark.consume(jws.signed(Self.part))
            }
        }

        @Test
        func `JWS.signed(by:) builds the signing input`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.signed(by:)", expected: 1) {
                Benchmark.consume(jws.signed { _ in Self.part })
            }
        }

        @Test
        func `JWS.isValid(by:) builds the signing input`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.isValid(by:)", expected: 1) {
                Benchmark.consume(jws.isValid { _, _, _ in true })
            }
        }

        @Test
        func `JWS.== compares in place`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.==(_:_:)", expected: 0) {
                Benchmark.consume(jws == jws)
            }
        }

        @Test
        func `JWS.hash(into:) hashes in place`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.hash(into:)", expected: 0) {
                Benchmark.consume(jws.hashValue)
            }
        }

        @Test
        func `JWS.description writes the compact text`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.description", expected: 4) {
                Benchmark.consume(jws.description)
            }
        }

        @Test
        func `JWS.serialize(_:into:) appends to the buffer`() throws {
            let jws = try IETF.RFC.`7515`.JWS(Self.text)
            Self.record("IETF.RFC.`7515`.JWS.serialize(_:into:)", expected: 5) {
                var codes: [ASCII.Code] = []
                IETF.RFC.`7515`.JWS.serialize(jws, into: &codes)
                Benchmark.consume(codes)
            }
        }
    }
#endif
