package se.oskarferens;

import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityManagerFactory;
import jakarta.persistence.Persistence;

import java.util.List;
import java.util.Map;

public class JpaPetLister {

    public static void main(String[] args) {
        // login from environment variables, the rest is in persistence.xml
        Map<String, String> props = Map.of(
                "jakarta.persistence.jdbc.url", DbConfig.url(),
                "jakarta.persistence.jdbc.user", DbConfig.user(),
                "jakarta.persistence.jdbc.password", DbConfig.password()
        );

        try (EntityManagerFactory emf = Persistence.createEntityManagerFactory("vetclinic", props);
             EntityManager em = emf.createEntityManager()) {

            List<Pet> pets = em.createQuery("SELECT p FROM Pet p ORDER BY p.id", Pet.class)
                    .getResultList();

            System.out.println("All pets (JPA):");
            for (Pet pet : pets) {
                System.out.println(pet);
            }
        }
    }
}