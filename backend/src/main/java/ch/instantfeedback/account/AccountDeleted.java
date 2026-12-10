package ch.instantfeedback.account;

import java.util.UUID;

/** Sent while an account is deleted, so other modules can drop their link to it. */
public record AccountDeleted(UUID userId) {
}
