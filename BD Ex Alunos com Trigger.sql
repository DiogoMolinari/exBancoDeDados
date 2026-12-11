create database SistemaEscolar;

use SistemaEscolar;


-- criacao das tabelas
create table aluno
(
	ra char(7) not null primary key,
	nome varchar(50) not null,
	cpf varchar(14) not null,

	constraint uq_cpf unique(cpf)
);

create table disciplina
(
	sigla char(4) not null primary key,
	nome varchar(50) not null,
	ementa varchar(2000) not null,
	cargaHoraria int not null,
);

create table matricula
(
	codigoMatricula int identity(1,1) not null,
	ano int not null,
	semestre int not null,
	nota1 decimal(3,1) null,
	nota2 decimal(3,1) null,
	situacao varchar(20) null,
	faltas int not null,
	sub decimal(3,1) null,
	encerramentoMatricula char(10) not null default 'Pendente',
	mediaFinal decimal(3,1) null,
	ra char(7) not null,
	sigla char(4) not null,


	constraint pk_codigo primary key (codigoMatricula),
	constraint uq_matricula unique (ano, semestre, ra, sigla),
	constraint fk_matricula_aluno foreign key (ra) references aluno(ra),
	constraint fk_matricula_disciplina foreign key (sigla) references disciplina(sigla)
);

create table AlunoFone
(
	numeroFone int not null primary key,
	telTipo varchar(20),
	ra char(7) not null,

	constraint fk_ra_alunoFone foreign key (ra) references aluno(ra)
);


-- criacao do trigger para calcular media e decidir situacao (aprovado ou reprovado)

create trigger calculaMedia
on matricula
after insert, update
as 
begin

	update m
	set

		mediaFinal =
		case 
			-- aprovado direto
			when m.sub is null then 
				(m.nota1 + m.nota2) / 2.0

			-- sub no lugar da nota1
			when m.nota1 <= m.nota2 and m.sub > m.nota1 then
				(m.sub + m.nota2) / 2.0

			-- sub no lugar da nota2
			when m.nota2 < m.nota1 and m.sub > m.nota2 then
				(m.nota1 + m.sub) / 2.0

			-- se sub for menor que as duas notas
			else
				(m.nota1 + m.nota2) / 2.0
		end
	from matricula m 
	inner join inserted i 
		on m.codigoMatricula = i.codigoMatricula;

	update m
	set situacao =
		case
			-- reprova por falta
			when m.faltas > (d.cargaHoraria * 0.25)
				then 'Reprovado por falta'

			-- aprovado
			when m.mediaFinal >= 6
				then 'Aprovado'

			-- reprova por nota
			else 'Reprovado por nota'
		end

		from matricula m
		inner join disciplina d
			on m.sigla = d.sigla
		inner join inserted i 
			on m.codigoMatricula = i.codigoMatricula;
end;
go


-- populacao das tabelas
insert into aluno
values 
('r053hj3', 'Diogo Cunha', '123.456.789-10'),
('r054hj4', 'Rafael Cunha', '234.564.897-22'),
('r055hj5', 'Rubens Cunha', '547.569.587-66');


insert into disciplina
values
('ESW1', 'Engenharia de Software', 'Conceitos de engenharia de software, requisitos e processos.', 60),
('BD01', 'Banco de Dados', 'Modelagem de dados, SQL e normalização.', 80),
('POO1', 'Programacao Orientada a Objetos', 'Classes, objetos, heranca e polimorfismo.', 80),
('ALG1', 'Algoritmos', 'Logica de programacao e estruturas de controle.', 60),
('WEB1', 'Desenvolvimento Web', 'HTML, CSS, JavaScript e conceitos web.', 60);
			

insert into Matricula
(ano, semestre, nota1, nota2, faltas, sub, RA, sigla)
values
(2027, 1, 9.0, 8.0, 2, NULL, 'r053hj3', 'ALG1'),
(2027, 1, 7.0, 8.0, 3, NULL, 'r053hj3', 'BD01'),
(2027, 1, 9.0, 5.0, 4, NULL, 'r053hj3', 'ESW1'),
(2027, 1, 4.0, 5.0, 15, NULL, 'r054hj4', 'POO1'),
(2027, 1, 6.0, 7.0, 1, NULL, 'r054hj4', 'ALG1'),
(2027, 1, 8.0, 9.0, 0, NULL, 'r055hj5', 'WEB1'),
(2027, 1, 3.0, 4.0, 20, NULL, 'r055hj5', 'BD01');
(2027, 2, 9.0, 8.0, 20, NULL, 'r054hj4', 'BD01'),
(2027, 2, 10.0, 9.0, 18, NULL, 'r055hj5', 'ESW1');


-- exibicao
select
    codigoMatricula,
    nota1,
    nota2,
    sub,
    mediaFinal,
    faltas,
    situacao,
	encerramentoMatricula
from matricula;


-- encerrar matricula
create proc encerrar_matricula
	@codigoMatricula int,
as
begin
	update matricula
	set encerramentoMatricula = 'Encerrado'
	where codigoMatricula = @codigoMatricula
		and encerramentoMatricula = 'Pendente';
end
go


-- encerrar matriculas/ano/semestre
create procedure EncerramentoMatriculas
	@pAno Int,
	@pSemestre int

as
begin
	set nocount on;

	declare @codigoMatricula int;
	declare @ra int;

	declare curMatriculas cursor local fast_forward for 
		select m.codigoMatricula, m.ra,
		from matricula m
		where m.ano = @pAno and m.semestre = @pSemestre;

	open curMatriculas;

	fetch next from curMatriculas
	into @codigoMatricula, @ra;

	while @@fetch_status = 0
	begin

		print 'Processando matrículas: ' + cast(@codigoMatricula as varchar) + ' | RA: ' + cast(@ra as varchar);

		fetch next from curMatriculas
		into @codigoMatricula, @ra;
	end;

	close curMatriculas;
	deallocate curMatriculas;
end;
go
