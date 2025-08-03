module YourPackage::escrow_distribution {
    use std::hash::sha3_256;
    use std::option::{Self, Option};
    use std::signer;
    use aptos_framework::timestamp;
    use aptos_framework::coin::{Self, Coin};
    use aptos_framework::guid::{Self, GUID};

    /// Escrow contract for atomic swaps with hashlock and timelock
    struct EscrowDistribution<phantom T> has key {
        id: GUID,
        maker: address,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>,
    }

    /// Create a new escrow distribution contract
    public fun create<T>(
        account: &signer,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>
    ): EscrowDistribution<T> {
        EscrowDistribution {
            id: guid::create(account),
            maker: signer::address_of(account),
            taker,
            hashlock,
            timelock,
            amount,
        }
    }

    /// Claim if secret is correct and caller is the taker
    public fun claim<T>(
        account: &signer,
        escrow: EscrowDistribution<T>,
        secret: vector<u8>
    ): Coin<T> {
        let hash = sha3_256(secret);
        assert!(signer::address_of(account) == escrow.taker, 0);
        assert!(hash == escrow.hashlock, 1);

        let EscrowDistribution { amount: coins, id: _, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        coins
    }

    /// Refund to maker if timelock expired and caller is the maker
    public fun refund<T>(
        account: &signer,
        escrow: EscrowDistribution<T>
    ): Coin<T> {
        assert!(signer::address_of(account) == escrow.maker, 2);
        assert!(timestamp::now_seconds() >= escrow.timelock, 3);

        let EscrowDistribution { amount: coins, id: _, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        coins
    }

    /// Get escrow details (view function)
    #[view]
    public fun get_details<T>(escrow: &EscrowDistribution<T>): (address, address, vector<u8>, u64) {
        (escrow.maker, escrow.taker, escrow.hashlock, escrow.timelock)
    }

    /// Get the amount of coins in the escrow
    #[view]
    public fun get_amount<T>(escrow: &EscrowDistribution<T>): u64 {
        coin::value(&escrow.amount)
    }

    /// Check if timelock has expired
    #[view]
    public fun is_expired<T>(escrow: &EscrowDistribution<T>): bool {
        timestamp::now_seconds() >= escrow.timelock
    }

    /// Verify if a secret matches the hashlock
    public fun verify_secret(secret: vector<u8>, hashlock: vector<u8>): bool {
        sha3_256(secret) == hashlock
    }

    /// Get maker address
    #[view]
    public fun get_maker<T>(escrow: &EscrowDistribution<T>): address {
        escrow.maker
    }

    /// Get taker address
    #[view]
    public fun get_taker<T>(escrow: &EscrowDistribution<T>): address {
        escrow.taker
    }

    /// Get hashlock
    #[view]
    public fun get_hashlock<T>(escrow: &EscrowDistribution<T>): vector<u8> {
        escrow.hashlock
    }

    /// Get timelock
    #[view]
    public fun get_timelock<T>(escrow: &EscrowDistribution<T>): u64 {
        escrow.timelock
    }
}