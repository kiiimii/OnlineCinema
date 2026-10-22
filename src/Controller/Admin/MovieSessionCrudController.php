<?php

namespace App\Controller\Admin;

use App\Entity\Administrator;
use App\Entity\MovieSession;
use Doctrine\ORM\EntityManagerInterface;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractCrudController;
use EasyCorp\Bundle\EasyAdminBundle\Field\AssociationField;
use EasyCorp\Bundle\EasyAdminBundle\Field\DateTimeField;
use EasyCorp\Bundle\EasyAdminBundle\Field\IdField;

class MovieSessionCrudController extends AbstractCrudController
{
    public static function getEntityFqcn(): string
    {
        return MovieSession::class;
    }

    public function configureFields(string $pageName): iterable
    {
        yield IdField::new('id')->hideOnForm();
        yield AssociationField::new('film', 'Фильм');
        yield AssociationField::new('hall', 'Зал');
        yield DateTimeField::new('sessionDate', 'Дата и время сеанса');
    }

    public function persistEntity(EntityManagerInterface $entityManager, object $entityInstance): void
    {
        $administrator = $this->getUser();
        if (!$entityInstance instanceof MovieSession || !$administrator instanceof Administrator) {
            throw new \LogicException('Для создания сеанса требуется вход администратора.');
        }

        $entityInstance->setAdministrator($administrator);
        parent::persistEntity($entityManager, $entityInstance);
    }
}
