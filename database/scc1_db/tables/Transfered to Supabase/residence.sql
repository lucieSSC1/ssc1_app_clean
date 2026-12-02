CREATE TABLE residence (
    id SERIAL PRIMARY KEY,
    glob_id INTEGER,
    adresse1 TEXT NOT NULL,
    adresse2 TEXT,
    ville TEXT NOT NULL,
    etat_province TEXT NOT NULL,
    code_postal TEXT NOT NULL,
    pays TEXT,
    casier_postal TEXT,
    telephone TEXT,
    commentaire TEXT,
    loyer NUMERIC(10,2),
    CONSTRAINT fk_residence_glob_info
        FOREIGN KEY (glob_id)
        REFERENCES glob_info(id)
        ON DELETE SET NULL
);