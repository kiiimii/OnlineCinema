<?php

namespace App\Controller\Admin;

use App\Entity\MaintenanceTask;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractCrudController;
use EasyCorp\Bundle\EasyAdminBundle\Field\AssociationField;
use EasyCorp\Bundle\EasyAdminBundle\Field\ChoiceField;
use EasyCorp\Bundle\EasyAdminBundle\Field\DateTimeField;
use EasyCorp\Bundle\EasyAdminBundle\Field\TextareaField;
use EasyCorp\Bundle\EasyAdminBundle\Field\TextField;

class MaintenanceTaskCrudController extends AbstractCrudController
{
    public static function getEntityFqcn(): string { return MaintenanceTask::class; }

    public function configureFields(string $pageName): iterable
    {
        yield TextField::new('title', 'Задача');
        yield TextareaField::new('description', 'Описание')->hideOnIndex();
        yield ChoiceField::new('type', 'Тип')->setChoices(['Проверка' => 'inspection', 'Ремонт' => 'repair', 'Настройка' => 'setup', 'Профилактика' => 'maintenance']);
        yield ChoiceField::new('priority', 'Приоритет')->setChoices(['Низкий' => 'low', 'Обычный' => 'normal', 'Высокий' => 'high', 'Критический' => 'critical']);
        yield ChoiceField::new('status', 'Статус')->setChoices(['Новая' => 'new', 'Назначена' => 'assigned', 'В работе' => 'in_progress', 'Ожидает детали' => 'waiting_parts', 'Выполнена' => 'done', 'Отменена' => 'cancelled']);
        yield AssociationField::new('hall', 'Зал')->formatValue(static fn ($value) => $value ? (string) $value : '—');
        yield AssociationField::new('technican', 'Техник')->formatValue(static fn ($value) => $value?->getFullname() ?? 'Не назначен');
        yield DateTimeField::new('dueAt', 'Срок')->setFormat('dd.MM.y HH:mm');
        yield TextareaField::new('completionNote', 'Отчёт техника')->hideOnIndex();
    }
}
