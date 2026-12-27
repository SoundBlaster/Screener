import Foundation

/// Compatibility with older peers that only accept string-valued experimental capabilities.
/// Screener's stdio server passes all values directly to MCP Swift SDK 1.0.0.
public enum MCPInitializeCompatibility {
    /// Filter non-string values only when forwarding to a legacy peer.
    public static func normalized(_ messageData: Data) -> Data {
        guard var message = (try? JSONSerialization.jsonObject(with: messageData)) as? [String: Any],
              message["method"] as? String == "initialize",
              var params = message["params"] as? [String: Any],
              var capabilities = params["capabilities"] as? [String: Any],
              let experimental = capabilities["experimental"] as? [String: Any],
              !experimental.values.allSatisfy({ $0 is String }) else {
            return messageData
        }

        let supportedValues = experimental.reduce(into: [String: String]()) { result, entry in
            if let value = entry.value as? String {
                result[entry.key] = value
            }
        }
        if supportedValues.isEmpty {
            capabilities.removeValue(forKey: "experimental")
        } else {
            capabilities["experimental"] = supportedValues
        }
        params["capabilities"] = capabilities
        message["params"] = params
        return (try? JSONSerialization.data(withJSONObject: message, options: [.sortedKeys])) ?? messageData
    }
}
