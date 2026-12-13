import Testing

@testable import KeyboardHandoff

@MainActor
struct BluetoothReleaseTests {
    @Test
    func completedRemovalReturnsWithoutWaitingForAnEvent() async throws {
        try await BluetoothRelease().wait(timeout: .zero) { true }
    }

    @Test
    func disconnectDuringRemovalIsBufferedUntilTheStateCheck() async throws {
        let release = BluetoothRelease()
        release.disconnected(nil, device: nil)
        var checks = 0
        try await release.wait(timeout: .zero) {
            checks += 1
            return checks == 2
        }
        #expect(checks == 2)
    }

    @Test
    func aDisconnectAloneDoesNotConfirmBondRemoval() async {
        let release = BluetoothRelease()
        release.disconnected(nil, device: nil)
        await #expect(throws: HandoffError.self) {
            try await release.wait(timeout: .zero) { false }
        }
    }

    @Test
    func stalePairingCanClearWithoutADisconnectEvent() async throws {
        var checks = 0
        try await BluetoothRelease().wait {
            checks += 1
            return checks == 2
        }
        #expect(checks == 2)
    }
}
