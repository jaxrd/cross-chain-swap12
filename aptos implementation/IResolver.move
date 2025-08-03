module YourPackage::i_resolver {
    use std::signer;
    use aptos_framework::coin::Coin;
    use aptos_framework::timestamp;

    /// Interface for resolver contracts - defines common functionality
    /// Note: Move doesn't have traits like Rust, so we define this as documentation
    /// and provide common function signatures that resolver implementations should follow
    
    /// Common resolver interface functions that implementations should provide:
    
    /// Resolve and claim function signature for resolver implementations
    /// Should validate conditions and allow claiming of escrowed funds
    public fun resolve_and_claim_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun resolve_and_claim<T>(
        //     account: &signer,
        //     resolver: &ResolverType,
        //     secret: vector<u8>
        // ): Coin<T>
        true
    }

    /// Resolve and refund function signature for resolver implementations  
    /// Should validate conditions and allow refunding of escrowed funds
    public fun resolve_and_refund_interface_doc<T>(): bool {
        // This is a documentation function showing the expected signature:
        // public fun resolve_and_refund<T>(
        //     account: &signer,
        //     resolver: &ResolverType
        // ): Coin<T>
        true
    }

    /// Common resolver state that implementations might include
    struct ResolverState has store, drop {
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
    #[view]
    public fun get_owner(state: &ResolverState): address {
        state.owner
    }

    #[view]
    public fun is_active(state: &ResolverState): bool {
        state.is_active
    }

    #[view]
    public fun get_resolution_deadline(state: &ResolverState): u64 {
        state.resolution_deadline
    }

    #[view]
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
    #[view]
    public fun is_deadline_passed(state: &ResolverState): bool {
        timestamp::now_seconds() >= state.resolution_deadline
    }

    #[view]
    public fun can_resolve(state: &ResolverState): bool {
        state.is_active
    }

    /// Check if account is authorized to use resolver
    #[view]
    public fun is_authorized(state: &ResolverState, account_addr: address): bool {
        state.owner == account_addr
    }

    /// Validate resolver conditions
    public fun validate_conditions(conditions: vector<u8>): bool {
        // Basic validation - conditions should not be empty
        !std::vector::is_empty(&conditions)
    }

    /// Check if resolver can be activated
    public fun can_activate(state: &ResolverState): bool {
        !state.is_active && timestamp::now_seconds() < state.resolution_deadline
    }

    /// Common error codes for resolver implementations
    const E_RESOLVER_INACTIVE: u64 = 100;
    const E_DEADLINE_PASSED: u64 = 101;
    const E_DEADLINE_NOT_PASSED: u64 = 102;
    const E_INVALID_CONDITIONS: u64 = 103;
    const E_UNAUTHORIZED_RESOLVER: u64 = 104;
    const E_RESOLVER_ALREADY_ACTIVE: u64 = 105;
    const E_INVALID_DEADLINE: u64 = 106;

    /// Error code getter functions
    public fun error_resolver_inactive(): u64 { E_RESOLVER_INACTIVE }
    public fun error_deadline_passed(): u64 { E_DEADLINE_PASSED }
    public fun error_deadline_not_passed(): u64 { E_DEADLINE_NOT_PASSED }
    public fun error_invalid_conditions(): u64 { E_INVALID_CONDITIONS }
    public fun error_unauthorized_resolver(): u64 { E_UNAUTHORIZED_RESOLVER }
    public fun error_resolver_already_active(): u64 { E_RESOLVER_ALREADY_ACTIVE }
    public fun error_invalid_deadline(): u64 { E_INVALID_DEADLINE }

    /// Constants for common resolver operations
    const MIN_RESOLUTION_TIME: u64 = 3600; // 1 hour in seconds
    const MAX_RESOLUTION_TIME: u64 = 31536000; // 1 year in seconds

    /// Get minimum resolution time
    public fun min_resolution_time(): u64 { MIN_RESOLUTION_TIME }

    /// Get maximum resolution time  
    public fun max_resolution_time(): u64 { MAX_RESOLUTION_TIME }

    /// Validate deadline is within acceptable range
    #[view]
    public fun is_valid_deadline(deadline: u64): bool {
        let now = timestamp::now_seconds();
        deadline > now + MIN_RESOLUTION_TIME && deadline < now + MAX_RESOLUTION_TIME
    }
}