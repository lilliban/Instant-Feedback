package ch.instantfeedback.business;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

public interface BusinessMemberRepository extends JpaRepository<BusinessMember, UUID> {

    Optional<BusinessMember> findByUserId(UUID userId);
}
