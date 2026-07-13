CREATE TABLE IF NOT EXISTS plcs (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    ip VARCHAR(50) NOT NULL,
    rack INTEGER DEFAULT 0,
    slot INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS tags (
    id SERIAL PRIMARY KEY,
    plc_id INTEGER REFERENCES plcs(id),
    name VARCHAR(100) NOT NULL,
    db_number INTEGER NOT NULL,
    byte_number INTEGER NOT NULL,
    bit_number INTEGER NOT NULL,
    data_type VARCHAR(20) DEFAULT 'bool',
    writable BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS current_states (
    id SERIAL PRIMARY KEY,
    tag_id INTEGER REFERENCES tags(id),
    value VARCHAR(100),
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS history (
    id SERIAL PRIMARY KEY,
    tag_id INTEGER REFERENCES tags(id),
    value VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS alarms (
    id SERIAL PRIMARY KEY,
    tag_id INTEGER REFERENCES tags(id),
    message TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO
    plcs (name, ip, rack, slot)
VALUES
    ('Main PLC', '192....', 0, 1);

INSERT INTO
    tags (
        plc_id,
        name,
        db_number,
        byte_number,
        bit_number,
        data_type,
        writable
    )
VALUES
    (1, 'sensor', 1, 0, 0, 'bool', true),
    (1, 'camera', 1, 0, 1, 'bool', false),
    (1, 'light', 1, 0, 2, 'bool', false);