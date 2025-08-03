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
        let mut computed_hash = leaf;
        let mut i = 0;
        let mut idx = index;
        let proof_length = vector::length(&proof);
        
        while (i < proof_length) {
            let proof_element = *vector::borrow(&proof, i);

            if (idx % 2 == 0) {
                // If index is even, current node is left child
                let mut combined = computed_hash;
                vector::append(&mut combined, proof_element);
                computed_hash = sha3_256(combined);
            } else {
                // If index is odd, current node is right child
                let mut combined = proof_element;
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
        let mut combined = left;
        vector::append(&mut combined, right);
        sha3_256(combined)
    }

    /// Compute the Merkle root from a list of leaves
    public fun compute_merkle_root(leaves: vector<vector<u8>>): vector<u8> {
        let mut current_level = leaves;
        
        while (vector::length(&current_level) > 1) {
            let mut next_level = vector::empty<vector<u8>>();
            let mut i = 0;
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
}