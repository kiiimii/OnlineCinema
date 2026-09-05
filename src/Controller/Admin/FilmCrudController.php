<?php

namespace App\Controller\Admin;

use App\Entity\Film;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractCrudController;
use EasyCorp\Bundle\EasyAdminBundle\Field\DateField;
use EasyCorp\Bundle\EasyAdminBundle\Field\IdField;
use EasyCorp\Bundle\EasyAdminBundle\Field\IntegerField;
use EasyCorp\Bundle\EasyAdminBundle\Field\TextField;

class FilmCrudController extends AbstractCrudController
{
    public static function getEntityFqcn(): string
    {
        return Film::class;
    }

    public function configureFields(string $pageName): iterable
    {
        yield IdField::new('id')->hideOnForm();
        yield TextField::new('name', 'Название фильма');
        yield TextField::new('genre', 'Жанр');
        yield IntegerField::new('duration', 'Длительность (мин)');
        yield TextField::new('restriction', 'Возрастной ценз');
        yield DateField::new('rentalPeriod', 'Период проката');
        yield TextField::new('companyName', 'Дистрибьютор');
        yield TextField::new('poster', 'Имя файла постера (например, poster1.jpg)');
        yield TextField::new('description', 'Описание фильма');
    }
}