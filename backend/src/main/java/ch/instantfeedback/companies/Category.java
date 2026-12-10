package ch.instantfeedback.companies;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "categories")
public class Category {

    @Id
    private String code;
    private String name;
    @Column(name = "name_de")
    private String nameDe;

    protected Category() {
    }

    public String getCode() { return code; }
    public String getName() { return name; }
    public String getNameDe() { return nameDe; }
}
