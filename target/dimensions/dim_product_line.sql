-- dim_product_line.sql
-- Consolidated product / line-of-business dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        DIM_PRODUCT_LINE   (MOT/HOM/TRV/PET)
--   Oracle          DIM_PRODUCT_LINE   (same codes, plus subcategory, pricing columns)
--   SQL Server P&C  DIM_PRODUCT_LINE   (same codes)
--   TPC-DS          DIM_PRODUCT_LINE   (adds LIA, EMP for commercial)
--   InsureCompare   DIM_PRODUCT_LINE   (same personal-lines codes)
--
-- Union of personal (MOT, HOM, TRV, PET) and commercial (LIA, EMP) codes.

CREATE TABLE IF NOT EXISTS dim_product_line (
    product_line_code   VARCHAR(10)     NOT NULL,   -- MOT / HOM / TRV / PET / LIA / EMP
    product_line_desc   VARCHAR(50)     NOT NULL,
    product_category    VARCHAR(30)     NOT NULL,   -- PERSONAL / COMMERCIAL
    product_subcategory VARCHAR(50),                -- Oracle: Private Car, Buildings & Contents, etc.
                                                    -- TPC-DS: Fleet, Business Premises, Liability
    regulatory_class    VARCHAR(20),                -- FCA classification

    CONSTRAINT pk_dim_product_line PRIMARY KEY (product_line_code)
);
