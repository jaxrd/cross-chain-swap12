module YourPackage::merkle_lib {
    use std::vector;
    use std::hash::sha3_256;

    /// Verifies a Merkle proof by hashing up the tree.
    /// Returns true if the leaf belongs to the Merkle tree with the given root.
    public fun verify_merkle_proof(
        leaf: vector<u8>,
        proof: vector<vector<u8>>,
        index: u64,
        root: vector<u8>
    ): bool {
        let computed_hash = leaf;
        let i = 0;
        let idx = index;
        let proof_length = vector::length(&proof);
        
        while (i < proof_length) {
            let proof_element = *vector::borrow(&proof, i);

            if (idx % 2 == 0) {
                // If index is even, current node is left child
                let combined = computed_hash;
                vector::append(&mut combined, proof_element);
                computed_hash = sha3_256(combined);
            } else {
                // If index is odd, current node is right child
                let combined = proof_element;
                vector::append(&mut combined, computed_hash);
                computed_hash = sha3_256(combined);
            };

            idx = idx / 2;
            i = i + 1;
        };

        computed_hash == root
    }

    /// Helper function to hash two nodes together
    public fun hash_pair(left: vector<u8>, right: vector<u8>): vector<u8> {
        let combined = left;
        vector::append(&mut combined, right);
        sha3_256(combined)
    }

    /// Compute the Merkle root from a list of leaves
    public fun compute_merkle_root(leaves: vector<vector<u8>>): vector<u8> {
        let current_level = leaves;
        
        while (vector::length(&current_level) > 1) {
            let next_level = vector::empty<vector<u8>>();
            let i = 0;
            let level_length = vector::length(&current_level);
            
            while (i < level_length) {
                if (i + 1 < level_length) {
                    // Pair exists
                    let left = *vector::borrow(&current_level, i);
                    let right = *vector::borrow(&current_level, i + 1);
                    vector::push_back(&mut next_level, hash_pair(left, right));
                    i = i + 2;
                } else {
                    // Odd number of nodes, promote the last one
                    let last = *vector::borrow(&current_level, i);
                    vector::push_back(&mut next_level, last);
                    i = i + 1;
                };
            };
            
            current_level = next_level;
        };
        
        *vector::borrow(&current_level, 0)
    }

    /// Verify multiple proofs at once for efficiency
    public fun verify_multiple_proofs(
        leaves: vector<vector<u8>>,
        proofs: vector<vector<vector<u8>>>,
        indices: vector<u64>,
        root: vector<u8>
    ): bool {
        let len = vector::length(&leaves);
        assert!(len == vector::length(&proofs), 1);
        assert!(len == vector::length(&indices), 2);
        
        let i = 0;
        while (i < len) {
            let leaf = *vector::borrow(&leaves, i);
            let proof = *vector::borrow(&proofs, i);
            let index = *vector::borrow(&indices, i);
            
            if (!verify_merkle_proof(leaf, proof, index, root)) {
                return false
            };
            i = i + 1;
        };
        
        true
    }

    /// Get the depth of a Merkle tree given the number of leaves
    public fun get_tree_depth(num_leaves: u64): u64 {
        if (num_leaves <= 1) return 0;
        
        let depth = 0;
        let power = 1;
        while (power < num_leaves) {
            power = power * 2;
            depth = depth + 1;
        };
        depth
    }

    /// Check if a number is a power of 2
    public fun is_power_of_2(n: u64): bool {
        n > 0 && (n & (n - 1)) == 0
    }
}