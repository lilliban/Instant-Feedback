package ch.instantfeedback.companies;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "companies")
public class Company {

    @Id
    private UUID id;
    @Column(nullable = false, length = 200)
    private String name;
    @Column(nullable = false, length = 100)
    private String category;
    @Column(length = 200)
    private String street;
    @Column(name = "postal_code", length = 20)
    private String postalCode;
    @Column(length = 100)
    private String city;
    private Double latitude;
    private Double longitude;
    @Column(name = "external_place_id", length = 200)
    private String externalPlaceId;
    @Enumerated(EnumType.STRING)
    @Column(name = "verification_status", nullable = false, length = 20)
    private VerificationStatus verificationStatus;
    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    protected Company() {
        // required by JPA
    }

    /** A company added by a user always starts as USER_CREATED. */
    public Company(UUID id, String name, String category, String street, String postalCode,
                   String city, VerifiedPlace place, Instant createdAt) {
        this.id = id;
        this.name = name;
        this.category = category;
        this.street = street;
        this.postalCode = postalCode;
        this.city = city;
        this.latitude = place.latitude();
        this.longitude = place.longitude();
        this.externalPlaceId = place.placeId();
        this.verificationStatus = VerificationStatus.USER_CREATED;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public String getName() { return name; }
    public String getCategory() { return category; }
    public String getStreet() { return street; }
    public String getPostalCode() { return postalCode; }
    public String getCity() { return city; }
    public VerificationStatus getVerificationStatus() { return verificationStatus; }

    public Double getLatitude() {
        return latitude;
    }

    public Double getLongitude() {
        return longitude;
    }
}
