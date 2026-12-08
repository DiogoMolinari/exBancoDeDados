--criação de tabelas
create table Aluno
(
	RA char(7) not null primary key,
	nome varchar(50) not null,
	cpf varchar(14) not null, 

	CONSTRAINT uq_cpf UNIQUE(cpf)
);

create table Disciplina
(
	sigla char(4) not null primary key,
	nome varchar(50) not null,
	ementa varchar(2000) not null,
	cargaHoraria int not null

);


create table Matricula
(
	codigoMatricula int identity(1,1) NOT NULL,
	ano int not null,
	semestre int not null,
	nota1 decimal null,
	nota2 decimal null,
	situacao varchar (20) not null,
	faltas int not null,
	sub decimal null,
	mediaFinal decimal null,
	RA char(7) not null,
	sigla char(4) not null,


	CONSTRAINT PK_Matricula
        PRIMARY KEY (ano, semestre, RA, sigla),

		CONSTRAINT uq_codigo UNIQUE(codigoMatricula),

    CONSTRAINT FK_Matricula_Aluno
        FOREIGN KEY (RA) REFERENCES Aluno(RA),

    CONSTRAINT FK_Matricula_Disciplina
        FOREIGN KEY (sigla) REFERENCES Disciplina(sigla)
);

create table AlunoFone
(
	numeroFone int not null primary key,
	telTipo varchar(20),
	RA char(7) not null,

	CONSTRAINT FK_AlunoFone_Aluno
FOREIGN KEY (RA) REFERENCES Aluno(RA)
);


-- inserção de dados
INSERT INTO Aluno
VALUES('r053hj3', 'Diogo', '123.456.789-10');

INSERT INTO Aluno
VALUES ('r123abc', 'Maria', '111.222.333-44');

INSERT INTO Aluno
VALUES ('r456def', 'João', '222.333.444-55');

INSERT INTO Aluno
VALUES ('r789ghi', 'Ana', '333.444.555-66');

INSERT INTO Aluno
VALUES ('r321xyz', 'Carlos', '444.555.666-77');


INSERT INTO Disciplina 
VALUES ('j964', 'Engenharia de Software', 'ementa vai aqui...', 60);

INSERT INTO Disciplina
VALUES ('bd01', 'Banco de Dados', 'Modelagem e SQL.', 80);

INSERT INTO Disciplina
VALUES ('poo1', 'Programação Orientada a Objetos', 'Conceitos de POO.', 60);

INSERT INTO Disciplina
VALUES ('red1', 'Redes de Computadores', 'Fundamentos de redes.', 60);

INSERT INTO Disciplina
VALUES ('so01', 'Sistemas Op..eracionais', 'Processos e memória.', 80);

INSERT INTO Disciplina
VALUES ('76b2', 'Cálculo Num. Operacional', 'Cálculos importantes na computação.', 60);

INSERT INTO Disciplina
VALUES ('d01f', 'Ciência de Dados', 'Conteúdo importante para trabalhar na área de dados.', 30);



INSERT INTO Matricula
VALUES
(2027, 1, 9.0, 8.0, 'aprovado', 0, NULL, 8.5, 'r053hj3', 'j964'),
(2027, 1, 7.0, 8.0, 'aprovado', 1, NULL, 7.5, 'r053hj3', 'bd01'),
(2027, 1, 9.0, 5.0, 'aprovado', 2, 8.0, 7.0, 'r053hj3', 'd01f');

INSERT INTO Matricula
VALUES
(2026, 2, 5.0, 4.0, 'aprovado', 4, 8.0, 6.5, 'r123abc', '76b2'),
(2026, 2, 8.0, 8.0, 'aprovado', 0, NULL, 8.0, 'r321xyz', '76b2'),
(2026, 2, 10.0, 10.0, 'aprovado', 0, NULL, 10.0, 'r456def', '76b2');

INSERT INTO Matricula
VALUES
(2025, 1, 9.0, 8.0, 'aprovado', 0, NULL, 8.5, 'r789ghi', 'poo1'),
(2025, 1, 3.0, 4.0, 'aprovado', 0, 10.0, 7.0, 'r789ghi', 'red1'),
(2025, 1, 2.0, 5.0, 'aprovado', 1, 10.0, 7.5, 'r789ghi', 'so01');


INSERT INTO AlunoFone
VALUES (999999999, 'pessoal', 'r053hj3');

INSERT INTO AlunoFone
VALUES (999111111, 'pessoal', 'r123abc');

INSERT INTO AlunoFone
VALUES (999222222, 'residencial', 'r456def');

INSERT INTO AlunoFone
VALUES (999333333, 'comercial', 'r789ghi');

INSERT INTO AlunoFone
VALUES (999444444, 'pessoal', 'r321xyz');


-- exibição das tabelas
select * from Aluno;
select * from Disciplina;
select * from Matricula;
select * from AlunoFone;


-- exibição matricula + aluno
SELECT m.codigoMatricula,
       a.nome,
       m.ano,
       m.semestre
FROM Aluno a
INNER JOIN Matricula m
    ON m.RA = a.RA;


-- boletim completo
SELECT
    a.RA,
    a.nome,
    a.cpf,
    m.codigoMatricula,
    m.ano,
    m.semestre,
    d.sigla,
    d.nome,
    d.cargaHoraria,
    m.faltas,
    m.nota1,
    m.nota2,
    m.sub,
    m.mediaFinal,
    m.situacao
FROM Aluno a
INNER JOIN Matricula m
    ON a.RA = m.RA
INNER JOIN Disciplina d
    ON m.sigla = d.sigla;
