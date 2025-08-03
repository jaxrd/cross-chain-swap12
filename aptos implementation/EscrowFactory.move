module YourPackage::escrow_factory {
    use std::signer;
    use aptos_framework::coin::{Self, Coin};
    use aptos_framework::guid::{Self, GUID};

    use YourPackage::escrow_source::{Self, EscrowSource};

    /// Factory for creating escrow contracts
    struct EscrowFactory has key {
        id: GUID,
        creator: address,
    }

    /// Create a new escrow factory
    public fun create_factory(account: &signer): EscrowFactory {
        EscrowFactory {
            id: guid::create(account),
            creator: signer::address_of(account),
        }
    }

    /// Spawns a new EscrowSource from the factory
    public fun create_escrow_source<T>(
        account: &signer,
        factory: &EscrowFactory,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>
    ): EscrowSource<T> {
        escrow_source::create<T>(
            account,
            taker,
            hashlock,
            timelock,
            amount
        )
    }

    /// Get factory details
    #[view]
    public fun get_factory_creator(factory: &EscrowFactory): address {
        factory.creator
    }

    /// Move factory to account's storage
    public fun store_factory(account: &signer, factory: EscrowFactory) {
        move_to(account, factory);
    }

    /// Create and store factory under sender's account
    public entry fun create_and_store_factory(account: &signer) {
        let factory = create_factory(account);
        move_to(account, factory);
    }

    /// Borrow factory from account's storage
    public fun borrow_factory(account_addr: address): &EscrowFactory acquires EscrowFactory {
        borrow_global<EscrowFactory>(account_addr)
    }

    /// Check if account has a factory
    #[view]
    public fun has_factory(account_addr: address): bool {
        exists<EscrowFactory>(account_addr)
    }

    /// Get factory ID
    #[view]
    public fun get_factory_id(factory: &EscrowFactory): GUID {
        factory.id
    }

    /// Remove factory from storage (destroy it)
    public fun destroy_factory(account: &signer) acquires EscrowFactory {
        let factory_addr = signer::address_of(account);
        assert!(exists<EscrowFactory>(factory_addr), 1);
        let EscrowFactory { id: _, creator: _ } = move_from<EscrowFactory>(factory_addr);
    }
}