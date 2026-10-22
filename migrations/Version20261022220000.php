<?php

declare(strict_types=1);

namespace DoctrineMigrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261022220000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Remove the obsolete technician assignment from hall';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('ALTER TABLE public.hall DROP COLUMN IF EXISTS technican_id');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('ALTER TABLE public.hall ADD COLUMN technican_id integer');
        $this->addSql('CREATE INDEX serv_fk ON public.hall (technican_id)');
        $this->addSql('ALTER TABLE public.hall ADD CONSTRAINT fk_hall_serv_technica FOREIGN KEY (technican_id) REFERENCES public.technican (technican_id) ON UPDATE RESTRICT ON DELETE SET NULL');
    }
}
