package se.oskarferens;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class JdbcPetLister {

    public static void main(String[] args) throws SQLException {
        System.out.println("All pets (JDBC):");
        printPets(listAllPets());

        System.out.println();
        System.out.println("findPetsByName(\"Rex\"):");
        printPets(findPetsByName("Rex"));

        // test with SQL injection, should find nothing
        System.out.println();
        System.out.println("findPetsByName(\"Rex' OR '1'='1\"):");
        printPets(findPetsByName("Rex' OR '1'='1"));
    }

    // task 7
    public static List<Pet> listAllPets() throws SQLException {
        String sql = "SELECT pet_id, name, owner_id FROM pet ORDER BY pet_id";
        try (Connection conn = DbConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            return readPets(rs);
        }
    }

    // task 8 - the name is sent as a parameter (?), not added to the SQL string
    public static List<Pet> findPetsByName(String name) throws SQLException {
        String sql = "SELECT pet_id, name, owner_id FROM pet WHERE name = ?";
        try (Connection conn = DbConfig.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, name);
            try (ResultSet rs = stmt.executeQuery()) {
                return readPets(rs);
            }
        }
    }

    private static List<Pet> readPets(ResultSet rs) throws SQLException {
        List<Pet> pets = new ArrayList<>();
        while (rs.next()) {
            pets.add(new Pet(rs.getInt("pet_id"), rs.getString("name"), rs.getInt("owner_id")));
        }
        return pets;
    }

    private static void printPets(List<Pet> pets) {
        if (pets.isEmpty()) {
            System.out.println("(no pets found)");
        }
        for (Pet pet : pets) {
            System.out.println(pet);
        }
    }
}