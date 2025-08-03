module YourPackage::escrow_distribution {
    use std::hash::sha3_256;
    use std::option::{Self, Option};
    use sui::tx_context::{Self, TxContext};
    use sui::clock::{Self, Clock};
    use sui::coin::{Self, Coin};
    use sui::transfer;
    use sui::object::{Self, UID};

    /// Escrow contract for atomic swaps with hashlock and timelock
    public struct EscrowDistribution<phantom T> has key {
        id: UID,
        maker: address,
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>,
    }

    /// Create a new escrow distribution contract
    public fun create<T>(
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>,
        ctx: &mut TxContext
    ): EscrowDistribution<T> {
        EscrowDistribution {
            id: object::new(ctx),
            maker: tx_context::sender(ctx),
            taker,
            hashlock,
            timelock,
            amount,
        }
    }

    /// Claim if secret is correct and caller is the taker
    public fun claim<T>(
        escrow: EscrowDistribution<T>,
        secret: vector<u8>,
        ctx: &mut TxContext
    ): Coin<T> {
        let hash = sha3_256(secret);
        assert!(tx_context::sender(ctx) == escrow.taker, 0);
        assert!(hash == escrow.hashlock, 1);

        let EscrowDistribution { amount: coins, id, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        object::delete(id);
        coins
    }

    /// Refund to maker if timelock expired and caller is the maker
    public fun refund<T>(
        escrow: EscrowDistribution<T>,
        clock: &Clock,
        ctx: &mut TxContext
    ): Coin<T> {
        assert!(tx_context::sender(ctx) == escrow.maker, 2);
        assert!(clock::timestamp_ms(clock) >= escrow.timelock, 3);

        let EscrowDistribution { amount: coins, id, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        object::delete(id);
        coins
    }

    /// Get escrow details (view function)
    public fun get_details<T>(escrow: &EscrowDistribution<T>): (address, address, vector<u8>, u64) {
        (escrow.maker, escrow.taker, escrow.hashlock, escrow.timelock)
    }

    /// Get the amount of coins in the escrow
    public fun get_amount<T>(escrow: &EscrowDistribution<T>): u64 {
        coin::value(&escrow.amount)
    }

    /// Check if timelock has expired
    public fun is_expired<T>(escrow: &EscrowDistribution<T>, clock: &Clock): bool {
        clock::timestamp_ms(clock) >= escrow.timelock
    }

    /// Verify if a secret matches the hashlock
    public fun verify_secret(secret: vector<u8>, hashlock: vector<u8>): bool {
        sha3_256(secret) == hashlock
    }
}