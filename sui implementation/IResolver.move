module YourPackage::i_resolver {
    use sui::tx_context::TxContext;
    use sui::coin::Coin;
    use sui::clock::Clock;

    /// Interface for resolver contracts - defines common functionality
    /// Note: Move doesn't have traits like Rust, so we define this as documentation
    /// and provide common function signatures that resolver implementations should follow
    
    /// Common resolver interface functions that implementations should provide:
    
    /// Resolve and claim function signature for resolver implementations
    /// Should validate conditions and allow claiming of escrowed funds
    public fun resolve_and_claim_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun resolve_and_claim<T>(
        //     resolver: &ResolverType,
        //     secret: vector<u8>,
        //     ctx: &mut TxContext
        // ): Coin<T>
        true
    }

    /// Resolve and refund function signature for resolver implementations  
    /// Should validate conditions and allow refunding of escrowed funds
    public fun resolve_and_refund_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun resolve_and_refund<T>(
        //     resolver: &ResolverType,
        //     clock: &Clock,
        //     ctx: &mut TxContext
        // ): Coin<T>
        true
    }

    /// Common resolver state that implementations might include
    public struct ResolverState has store, drop {
        owner: address,
        is_active: bool,
        resolution_deadline: u64,
        conditions: vector<u8>, // Custom conditions data
    }

    /// Helper function to create resolver state
    public fun create_resolver_state(
        owner: address,
        is_active: bool,
        resolution_deadline: u64,
        conditions: vector<u8>
    ): ResolverState {
        ResolverState {
            owner,
            is_active,
            resolution_deadline,
            conditions,
        }
    }

    /// Getter functions for resolver state
    public fun get_owner(state: &ResolverState): address {
        state.owner
    }

    public fun is_active(state: &ResolverState): bool {
        state.is_active
    }

    public fun get_resolution_deadline(state: &ResolverState): u64 {
        state.resolution_deadline
    }

    public fun get_conditions(state: &ResolverState): vector<u8> {
        state.conditions
    }

    /// Update resolver state functions
    public fun set_active_status(state: &mut ResolverState, active: bool) {
        state.is_active = active;
    }

    public fun update_deadline(state: &mut ResolverState, new_deadline: u64) {
        state.resolution_deadline = new_deadline;
    }

    public fun update_conditions(state: &mut ResolverState, new_conditions: vector<u8>) {
        state.conditions = new_conditions;
    }

    /// Validation functions
    public fun is_deadline_passed(state: &ResolverState, clock: &Clock): bool {
        sui::clock::timestamp_ms(clock) >= state.resolution_deadline
    }

    public fun can_resolve(state: &ResolverState): bool {
        state.is_active
    }

    /// Common error codes for resolver implementations
    const E_RESOLVER_INACTIVE: u64 = 100;
    const E_DEADLINE_PASSED: u64 = 101;
    const E_DEADLINE_NOT_PASSED: u64 = 102;
    const E_INVALID_CONDITIONS: u64 = 103;
    const E_UNAUTHORIZED_RESOLVER: u64 = 104;

    /// Error code getter functions
    public fun error_resolver_inactive(): u64 { E_RESOLVER_INACTIVE }
    public fun error_deadline_passed(): u64 { E_DEADLINE_PASSED }
    public fun error_deadline_not_passed(): u64 { E_DEADLINE_NOT_PASSED }
    public fun error_invalid_conditions(): u64 { E_INVALID_CONDITIONS }
    public fun error_unauthorized_resolver(): u64 { E_UNAUTHORIZED_RESOLVER }
}