// NATIVE · Engine
// The only door to the Rust engine (native/ at the project root). Nothing
// else imports the bindings that UniFFI generates.

package com.mcfactory.mangareader.native

import uniffi.manga_engine.engineVersion

object Engine {
    /** Version of the Rust crate; null if it was not built for this processor. */
    fun version(): String? = try {
        engineVersion()
    } catch (_: LinkageError) {
        null
    }
}
