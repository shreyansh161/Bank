CREATE DATABASE IF NOT EXISTS bank_marketing;
USE bank_marketing;

DROP TABLE IF EXISTS bank_marketing;
CREATE TABLE bank_marketing (
  row_id         INT NOT NULL PRIMARY KEY,
  age            INT,
  job            VARCHAR(20),
  marital        VARCHAR(10),
  education      VARCHAR(25),
  credit_default VARCHAR(10),
  housing        VARCHAR(10),
  loan           VARCHAR(10),
  contact        VARCHAR(10),
  month          VARCHAR(3),
  day_of_week    VARCHAR(3),
  duration       INT,
  campaign       INT,
  pdays          INT,
  previous       INT,
  poutcome       VARCHAR(15),
  emp_var_rate   DOUBLE,
  cons_price_idx DOUBLE,
  cons_conf_idx  DOUBLE,
  euribor3m      DOUBLE,
  nr_employed    DOUBLE,
  y              VARCHAR(3)
);

DESCRIBE bank_marketing;

