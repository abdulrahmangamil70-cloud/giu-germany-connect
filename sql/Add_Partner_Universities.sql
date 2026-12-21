USE GIUGermanyConnect;
GO

IF NOT EXISTS (SELECT 1 FROM University WHERE name = 'German University in Cairo')
BEGIN
    INSERT INTO University (name, country, city, description)
    VALUES ('German University in Cairo', 'Egypt', 'New Cairo', 'Partner for joint activities and exchanges');

    INSERT INTO Partner_University (uni_id, partnership_status, contact_info)
    VALUES (SCOPE_IDENTITY(), 'Active', 'international.office@guc.example');
END
GO

DECLARE @giuBerlinId INT = (SELECT TOP 1 uni_id FROM University WHERE name = 'German International University Berlin');

IF @giuBerlinId IS NULL
BEGIN
    INSERT INTO University (name, country, city, description)
    VALUES (
        'German International University Berlin',
        'Germany',
        'Berlin',
        'GIU Berlin campus (Am Borsigturm 162, 13507 Berlin) offering German-accredited Engineering, Management and Design programs'
    );
    SET @giuBerlinId = SCOPE_IDENTITY();

    INSERT INTO Partner_University (uni_id, partnership_status, contact_info)
    VALUES (@giuBerlinId, 'Active', 'Admission@giu-berlin.de | +49 30 43660386-10');
END
ELSE
BEGIN
    UPDATE University
    SET country = 'Germany',
        city = 'Berlin',
        description = 'GIU Berlin campus (Am Borsigturm 162, 13507 Berlin) offering German-accredited Engineering, Management and Design programs'
    WHERE uni_id = @giuBerlinId;

    IF EXISTS (SELECT 1 FROM Partner_University WHERE uni_id = @giuBerlinId)
    BEGIN
        UPDATE Partner_University
        SET partnership_status = 'Active',
            contact_info = 'Admission@giu-berlin.de | +49 30 43660386-10'
        WHERE uni_id = @giuBerlinId;
    END
    ELSE
    BEGIN
        INSERT INTO Partner_University (uni_id, partnership_status, contact_info)
        VALUES (@giuBerlinId, 'Active', 'Admission@giu-berlin.de | +49 30 43660386-10');
    END
END

IF NOT EXISTS (SELECT 1 FROM Partner_Department WHERE partner_uni_id = @giuBerlinId AND name = 'Engineering & Technology')
    INSERT INTO Partner_Department (name, description, partner_uni_id)
    VALUES ('Engineering & Technology', 'Media Engineering, Information Engineering, Mechatronics & Architecture', @giuBerlinId);

IF NOT EXISTS (SELECT 1 FROM Partner_Department WHERE partner_uni_id = @giuBerlinId AND name = 'Business & Management')
    INSERT INTO Partner_Department (name, description, partner_uni_id)
    VALUES ('Business & Management', 'Management, Finance & Economics, Accounting and Marketing', @giuBerlinId);

IF NOT EXISTS (SELECT 1 FROM Partner_Department WHERE partner_uni_id = @giuBerlinId AND name = 'Design')
    INSERT INTO Partner_Department (name, description, partner_uni_id)
    VALUES ('Design', 'Bachelor and Master programs in Design', @giuBerlinId);
GO
