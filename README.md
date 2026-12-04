# Assignment 2 - vetclinic

A small database for a vet clinic (MySQL 8.0 in Docker), and Java classes that read from it
with JDBC and JPA/Hibernate.

- `sql/vetclinic.sql` - all SQL (task 2-6 and 9)
- `src/main/java/se/oskarferens/` - Java code (task 7-8)
- `src/main/resources/META-INF/persistence.xml` - JPA settings

## How to run

MySQL runs in Docker on port 3308. The Java code reads the database login from environment
variables, so no password is saved in the code:

```
DB_URL=jdbc:mysql://localhost:3308/vetclinic
DB_USER=root
DB_PASSWORD=root
```

I set them in IntelliJ under Run -> Edit Configurations -> Environment variables.
Run `sql/vetclinic.sql` first, then `JdbcPetLister` and `JpaPetLister`.

---

## Part A

### Task 1

Anna Berg's phone number `070-111 11 11` is saved in three rows. If Anna gets a new number,
all three rows have to be changed. If I forget one of them, the table has two different
phone numbers for the same person and nobody knows which one is right. This is an update
anomaly.

### Task 2 and 3

The SQL is in `sql/vetclinic.sql`. The spreadsheet is split into three tables:

```
owner 1 ---- * pet 1 ---- * visit
```

One owner can have many pets, and one pet can have many visits. `pet.owner_id` and
`visit.pet_id` are foreign keys. Now Anna and her phone number are only saved once.

```
SELECT COUNT(*) FROM owner;  -- 4 (Anna, Erik, Sara and me)
SELECT COUNT(*) FROM pet;    -- 5 (Rex, Misse, Bella, Pelle and my cat Simba)
SELECT COUNT(*) FROM visit;  -- 6
```

---

## Part B

### Task 4

I added the rules with `ALTER TABLE`:

```sql
ALTER TABLE pet MODIFY name VARCHAR(50) NOT NULL;
ALTER TABLE owner ADD CONSTRAINT uq_owner_phone UNIQUE (phone);
ALTER TABLE visit ADD CONSTRAINT chk_visit_fee CHECK (fee >= 0);
```

The first time I ran the INSERTs from task 3 twice by mistake, so Anna Berg was saved two
times. Then the UNIQUE rule could not be added, because the table already had two rows with
the same phone number. I dropped the database, ran everything again and checked the rules
with `information_schema.TABLE_CONSTRAINTS`.

### Task 5

FOREIGN KEY - a pet with an owner that does not exist:

```sql
INSERT INTO pet (name, species, owner_id) VALUES ('Ghost', 'Katt', 999);
```
```
[23000][1452] Cannot add or update a child row: a foreign key constraint fails (`vetclinic`.`pet`, CONSTRAINT `fk_pet_owner` FOREIGN KEY (`owner_id`) REFERENCES `owner` (`owner_id`))
```

CHECK - a negative fee:

```sql
INSERT INTO visit (pet_id, visit_date, diagnosis, fee) VALUES (1, '2026-05-01', 'Kontroll', -100);
```
```
[HY000][3819] Check constraint 'chk_visit_fee' is violated.
```

UNIQUE - the same phone number as Anna:

```sql
INSERT INTO owner (name, phone) VALUES ('Anna Kopia', '070-111 11 11');
```
```
[23000][1062] Duplicate entry '070-111 11 11' for key 'owner.uq_owner_phone'
```

None of the rows were saved (the counts were still 4, 5, 6), so the rules work.

### Task 6

Sara gives her rabbit Pelle to a new owner, Lisa Ek:

```sql
START TRANSACTION;
INSERT INTO owner (name, phone) VALUES ('Lisa Ek', '070-555 55 55');
UPDATE pet SET owner_id = LAST_INSERT_ID() WHERE pet_id = 4;
COMMIT;
```

Both changes are saved together at `COMMIT`, so Pelle can't end up with an owner that
doesn't exist.

I used `LAST_INSERT_ID()` instead of writing the id myself, and that was a good choice.
I expected Lisa to get owner_id 5, but she got 6. The INSERT with "Anna Kopia" in task 5
failed, but it had already used number 5 from AUTO_INCREMENT, and a failed INSERT does not
give the number back.

---

## Part C

### Task 7

`JdbcPetLister` uses SQL that I wrote myself:

```sql
SELECT pet_id, name, owner_id FROM pet ORDER BY pet_id
```

`JpaPetLister` uses the JPQL query `SELECT p FROM Pet p ORDER BY p.id`, and Hibernate
logs this SQL (`hibernate.show_sql` in `persistence.xml`):

```sql
select
    p1_0.pet_id,
    p1_0.name,
    p1_0.owner_id
from
    pet p1_0
order by
    p1_0.pet_id
```

Both classes print the same result:

```
1 Rex (owner 1)
2 Misse (owner 1)
3 Bella (owner 2)
4 Pelle (owner 6)
5 Simba (owner 4)
```

Differences:

- The SQL does the same thing, but in JPA I don't write it myself. I write JPQL, which
  uses the class `Pet` and the field `id`, and Hibernate translates it to SQL with the
  table and column names from the annotations in `Pet`.
- Hibernate makes its own alias (`p1_0`) and takes the columns from the entity.
- In JDBC I have to read every column from the `ResultSet` and create the `Pet` objects
  myself. In JPA Hibernate does that for me.
- JDBC is more code, but I have full control over the SQL. JPA is less code, but I have to
  turn on logging to see what SQL is actually sent to the database.

### Task 8

`findPetsByName(String name)` in `JdbcPetLister` uses a `PreparedStatement` with `?`:

```java
String sql = "SELECT pet_id, name, owner_id FROM pet WHERE name = ?";
try (Connection conn = DbConfig.getConnection();
     PreparedStatement stmt = conn.prepareStatement(sql)) {
    stmt.setString(1, name);
    ...
}
```

The name is sent to the database as a value and never becomes part of the SQL text, so
SQL injection does not work. I tested it:

```
findPetsByName("Rex"):
1 Rex (owner 1)

findPetsByName("Rex' OR '1'='1"):
(no pets found)
```

With string concat the second call would become `WHERE name = 'Rex' OR '1'='1'` and return
all pets. `try-with-resources` closes the connection, statement and result set automatically.

---

## Part D

### Task 9

The SQL is at the end of `sql/vetclinic.sql`. I created a table `species`, copied the
species from `pet` with `INSERT ... SELECT DISTINCT`, added `pet.species_id`, filled it
with `UPDATE ... JOIN`, added a foreign key and dropped the old text column.

The first time, the UPDATE did not run, because IntelliJ asks for confirmation before an
UPDATE without WHERE, and the rest of the statements stopped. So `species_id` was empty, no
foreign key was added and a test pet with species_id 999 was saved. I deleted the test row,
ran the statements one by one and checked with `SELECT * FROM pet WHERE species_id IS NULL`
that every pet got a species before I added the foreign key.

When species was free text, nothing stopped me from writing `Hund`, `hund` or `Hnud` for
the same species. And if a species name had to be changed, I had to update every pet with
that species, which is the same update anomaly as in task 1. Now every species is saved
once, and the foreign key only accepts species that exist:

```sql
INSERT INTO pet (name, owner_id, species_id) VALUES ('Nemo', 1, 999);
```
```
[23000][1452] Cannot add or update a child row: a foreign key constraint fails (`vetclinic`.`pet`, CONSTRAINT `fk_pet_species` FOREIGN KEY (`species_id`) REFERENCES `species` (`species_id`))
```

My Java classes don't use the species column, so they still work after this change.

### Task 10

Sometimes you choose to not normalize on purpose, for example when the data is read much
more often than it is changed, or when you need to save how something looked at a certain
time.

Example: the fee in `visit`. The clinic could have a price list table and only link to it,
but then an old visit would show the new price when the prices go up. By saving the fee
directly in the visit row, the visit keeps the price that was actually paid. It is the same
with an address on an invoice, which should not change if the customer moves later.

Another example is reports. A report table with precalculated totals per month is
duplicated data, but it is much faster than joining and summing all visits every time.
The cost is that the duplicated data must be updated correctly, so it is mostly done for
data that is read a lot and changes rarely.