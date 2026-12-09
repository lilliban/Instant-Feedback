package ch.instantfeedback.account;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface RefreshTokenRepository extends JpaRepository<RefreshToken, String> {

    /** Returns 0 if another request already used the token. */
    @Modifying
    @Query("delete from RefreshToken t where t.tokenHash = :hash")
    int consume(String hash);
}
