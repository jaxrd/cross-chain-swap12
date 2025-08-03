module YourPackage::i_escrow {
    use std::signer;
    use aptos_framework::timestamp;
    use aptos_framework::coin::Coin;
    use aptos_framework::guid::GUID;

    /// Interface for escrow contracts - defines common functionality
    /// Note: Move doesn't have traits like Rust, so we define this as documentation
    /// and provide common function signatures that escrow implementations should follow
    
    /// Common escrow interface functions that implementations should provide:
    
    /// Claim function signature for escrow implementations
    /// Should verify secret and transfer coins to the rightful claimer
    public fun claim_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun claim<T>(
        //     account: &signer,
        //     escrow: EscrowType<T>,
        //     secret: vector<u8>
        // ): Coin<T>
        true
    }

    /// Refund function signature for escrow implementations  
    /// Should check timelock expiry and refund to maker
    public fun refund_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun refund<T>(
        //     account: &signer,
        //     escrow: EscrowType<T>
        // ): Coin<T>
        true
    }

    /// Common escrow state that implementations should include
    struct EscrowState has store, drop {
        maker: address,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
    }

    /// Helper function to create escrow state
    public fun create_escrow_state(
        maker: address,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
    ): EscrowState {
        EscrowState {
            maker,
            taker,
            hashlock,
            timelock,
        }
    }

    /// Getter functions for escrow state
    #[view]
    public fun get_maker(state: &EscrowState): address {
        state.maker
    }

    #[view]
    public fun get_taker(state: &EscrowState): address {
        state.taker
    }

    #[view]
    public fun get_hashlock(state: &EscrowState): vector<u8> {
        state.hashlock
    }

    #[view]
    public fun get_timelock(state: &EscrowState): u64 {
        state.timelock
    }

    /// Check if timelock has expired for given state
    #[view]
    public fun is_timelock_expired(state: &EscrowState): bool {
        timestamp::now_seconds() >= state.timelock
    }

    /// Validate escrow state parameters
    public fun validate_escrow_state(
        maker: address,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64
    ): bool {
        // Check that addresses are different
        maker != taker &&
        // Check that hashlock is not empty
        !std::vector::is_empty(&hashlock) &&
        // Check that timelock is in the future
        timelock > timestamp::now_seconds()
    }

    /// Common error codes for escrow implementations
    const E_INVALID_MAKER: u64 = 1;
    const E_INVALID_TAKER: u64 = 2;
    const E_INVALID_SECRET: u64 = 3;
    const E_TIMELOCK_NOT_EXPIRED: u64 = 4;
    const E_TIMELOCK_EXPIRED: u64 = 5;
    const E_INVALID_HASHLOCK: u64 = 6;
    const E_SAME_MAKER_TAKER: u64 = 7;

    /// Get error code for invalid maker
    public fun error_invalid_maker(): u64 { E_INVALID_MAKER }

    /// Get error code for invalid taker  
    public fun error_invalid_taker(): u64 { E_INVALID_TAKER }

    /// Get error code for invalid secret
    public fun error_invalid_secret(): u64 { E_INVALID_SECRET }

    /// Get error code for timelock not expired
    public fun error_timelock_not_expired(): u64 { E_TIMELOCK_NOT_EXPIRED }

    /// Get error code for timelock expired
    public fun error_timelock_expired(): u64 { E_TIMELOCK_EXPIRED }

    /// Get error code for invalid hashlock
    public fun error_invalid_hashlock(): u64 { E_INVALID_HASHLOCK }

    /// Get error code for same maker and taker
    public fun error_same_maker_taker(): u64 { E_SAME_MAKER_TAKER }
}