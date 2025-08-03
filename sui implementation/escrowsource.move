module YourPackage::escrow_source {
    use std::hash::sha2_256;
    use std::option::{Self, Option};
    use sui::transfer;
    use sui::tx_context::{Self, TxContext};
    use sui::object::{Self, UID};
    use sui::clock::{Self, Clock};
    use sui::coin::{Self, Coin};

    /// Escrow contract for atomic swaps with hashlock and timelock
    public struct EscrowSource<phantom T> has key {
        id: UID,
        maker: address,
        taker: address,
        hashlock: vector<u8>, // hash of the secret
        timelock: u64,        // UNIX timestamp in milliseconds
        amount: Coin<T>,
    }

    /// Create a new escrow source contract
    public fun create<T>(
        taker: address,
        hashlock: vector<u8>,
        timelock: u64,
        amount: Coin<T>,
        ctx: &mut TxContext
    ): EscrowSource<T> {
        EscrowSource {
            id: object::new(ctx),
            maker: tx_context::sender(ctx),
            taker,
            hashlock,
            timelock,
            amount,
        }
    }

    /// Cancel/refund the escrow if timelock has expired and caller is the maker
    public fun cancel<T>(
        escrow: EscrowSource<T>,
        clock: &Clock,
        ctx: &mut TxContext
    ): Coin<T> {
        assert!(tx_context::sender(ctx) == escrow.maker, 0);
        assert!(clock::timestamp_ms(clock) >= escrow.timelock, 1);
        
        let EscrowSource { amount: coin, id, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        object::delete(id);
        coin
    }

    /// Claim the escrow if secret is correct and caller is the taker
    public fun claim<T>(
        escrow: EscrowSource<T>,
        secret: vector<u8>,
        ctx: &mut TxContext
    ): Coin<T> {
        let preimage_hash = sha2_256(secret);
        assert!(tx_context::sender(ctx) == escrow.taker, 0);
        assert!(preimage_hash == escrow.hashlock, 1);
        
        let EscrowSource { amount: coin, id, maker: _, taker: _, hashlock: _, timelock: _ } = escrow;
        object::delete(id);
        coin
    }

    /// Get escrow details (view function)
    public fun get_details<T>(escrow: &EscrowSource<T>): (address, address, vector<u8>, u64) {
        (escrow.maker, escrow.taker, escrow.hashlock, escrow.timelock)
    }

    /// Get the amount of coins in the escrow
    public fun get_amount<T>(escrow: &EscrowSource<T>): u64 {
        coin::value(&escrow.amount)
    }

    /// Check if timelock has expired
    public fun is_expired<T>(escrow: &EscrowSource<T>, clock: &Clock): bool {
        clock::timestamp_ms(clock) >= escrow.timelock
    }

    /// Verify if a secret matches the hashlock
    public fun verify_secret(secret: vector<u8>, hashlock: vector<u8>): bool {
        sha2_256(secret) == hashlock
    }

    /// Get maker address
    public fun get_maker<T>(escrow: &EscrowSource<T>): address {
        escrow.maker
    }

    /// Get taker address
    public fun get_taker<T>(escrow: &EscrowSource<T>): address {
        escrow.taker
    }
}