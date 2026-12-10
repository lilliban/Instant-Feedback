package ch.instantfeedback.business;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.util.UUID;

@Entity
@Table(name = "business_members")
public class BusinessMember {

    @Id
    @Column(name = "company_id")
    private UUID companyId;
    @Column(name = "user_id")
    private UUID userId;

    protected BusinessMember() {
    }

    BusinessMember(UUID companyId, UUID userId) {
        this.companyId = companyId;
        this.userId = userId;
    }

    UUID getCompanyId() { return companyId; }
}
