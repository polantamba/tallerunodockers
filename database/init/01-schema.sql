-- Esquema inicial de la base de datos mediadb
-- Compatible con la entidad JPA com.polprojects.tallerunodockers.model.Media

CREATE TABLE IF NOT EXISTS media (
    id            BIGSERIAL PRIMARY KEY,
    titulo        VARCHAR(150) NOT NULL,
    tipo          VARCHAR(50)  NOT NULL,
    anio          INTEGER,
    calificacion  DOUBLE PRECISION,
    visto         BOOLEAN DEFAULT FALSE
);

-- Datos semilla para que el dashboard de Grafana tenga informacion real que graficar
INSERT INTO media (titulo, tipo, anio, calificacion, visto) VALUES
    ('Breaking Bad',            'serie',    2008, 9.5, TRUE),
    ('El Padrino',               'pelicula', 1972, 9.2, TRUE),
    ('Stranger Things',          'serie',    2016, 8.7, TRUE),
    ('Interstellar',             'pelicula', 2014, 8.9, TRUE),
    ('The Office',               'serie',    2005, 8.9, TRUE),
    ('Parasite',                 'pelicula', 2019, 8.6, TRUE),
    ('Game of Thrones',          'serie',    2011, 9.3, TRUE),
    ('El Origen',                'pelicula', 2010, 8.8, TRUE),
    ('The Crown',                'serie',    2016, 8.6, FALSE),
    ('Whiplash',                 'pelicula', 2014, 8.5, TRUE),
    ('Dark',                     'serie',    2017, 8.8, TRUE),
    ('Pulp Fiction',             'pelicula', 1994, 8.9, TRUE),
    ('Better Call Saul',         'serie',    2015, 8.9, FALSE),
    ('Coco',                     'pelicula', 2017, 8.4, TRUE),
    ('The Mandalorian',          'serie',    2019, 8.7, TRUE),
    ('Joker',                    'pelicula', 2019, 8.4, TRUE),
    ('Chernobyl',                'serie',    2019, 9.4, TRUE),
    ('La La Land',               'pelicula', 2016, 8.0, FALSE),
    ('Peaky Blinders',           'serie',    2013, 8.8, FALSE),
    ('Dune',                     'pelicula', 2021, 8.0, TRUE)
ON CONFLICT DO NOTHING;
