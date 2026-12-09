package ch.instantfeedback.companies;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CompanyRepository extends JpaRepository<Company, UUID> {

    /**
     * Empty strings mean "no filter". Null parameters are avoided on purpose,
     * because PostgreSQL cannot always infer the type of a null bind parameter.
     */
    @Query("""
            select c from Company c
            where lower(c.name) like lower(concat('%', :query, '%'))
              and (:category = '' or lower(c.category) = lower(:category))
            order by c.name
            """)
    List<Company> search(@Param("query") String query, @Param("category") String category);

    /**
     * Same filter, nearest first. The location is only used for sorting and is not saved.
     * lonScale is cos(latitude), good enough to order places that are close to each other.
     */
    @Query("""
            select c from Company c
            where lower(c.name) like lower(concat('%', :query, '%'))
              and (:category = '' or lower(c.category) = lower(:category))
            order by (c.latitude - :lat) * (c.latitude - :lat)
                   + (c.longitude - :lon) * (c.longitude - :lon) * :lonScale * :lonScale
                   asc nulls last, c.name
            """)
    List<Company> searchNearby(@Param("query") String query, @Param("category") String category,
                               @Param("lat") double lat, @Param("lon") double lon,
                               @Param("lonScale") double lonScale);

    Optional<Company> findFirstByNameIgnoreCaseAndStreetIgnoreCaseAndPostalCodeIgnoreCaseAndCityIgnoreCase(
            String name, String street, String postalCode, String city);
}
