#if canImport(MCP)
import MCP

/// The MCP SDK now decodes object-valued client capabilities directly.
@available(*, deprecated, renamed: "StdioTransport")
public typealias CodexCompatibleStdioTransport = StdioTransport
#endif
