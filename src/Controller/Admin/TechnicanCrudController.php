<?php

namespace App\Controller\Admin;

use App\Entity\Administrator;
use App\Entity\Client;
use App\Entity\Technican;
use Doctrine\ORM\EntityManagerInterface;
use EasyCorp\Bundle\EasyAdminBundle\Config\Action;
use EasyCorp\Bundle\EasyAdminBundle\Config\Actions;
use EasyCorp\Bundle\EasyAdminBundle\Config\Crud;
use EasyCorp\Bundle\EasyAdminBundle\Controller\AbstractCrudController;
use EasyCorp\Bundle\EasyAdminBundle\Field\EmailField;
use EasyCorp\Bundle\EasyAdminBundle\Field\TextField;
use Symfony\Component\Form\Extension\Core\Type\PasswordType;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;
use Symfony\Component\Validator\Constraints as Assert;
use Symfony\Component\Validator\Context\ExecutionContextInterface;

class TechnicanCrudController extends AbstractCrudController
{
    public function __construct(
        private readonly EntityManagerInterface $entityManager,
        private readonly UserPasswordHasherInterface $passwordHasher,
    ) {
    }

    public static function getEntityFqcn(): string
    {
        return Technican::class;
    }

    public function configureCrud(Crud $crud): Crud
    {
        return $crud
            ->setEntityLabelInSingular('Техник')
            ->setEntityLabelInPlural('Техники')
            ->setPageTitle(Crud::PAGE_NEW, 'Зарегистрировать техника')
            ->setDefaultSort(['id' => 'DESC']);
    }

    public function configureActions(Actions $actions): Actions
    {
        return $actions
            ->update(Crud::PAGE_INDEX, Action::NEW, static fn (Action $action) => $action->setLabel('Зарегистрировать техника'))
            ->disable(Action::DELETE, Action::BATCH_DELETE);
    }

    public function configureFields(string $pageName): iterable
    {
        yield TextField::new('fullname', 'ФИО');
        yield EmailField::new('email', 'Email')
            ->setFormTypeOption('constraints', [new Assert\Callback(
                function (?string $email, ExecutionContextInterface $context): void {
                    if (!$email) {
                        return;
                    }

                    foreach ([Client::class, Administrator::class] as $userClass) {
                        if ($this->entityManager->getRepository($userClass)->findOneBy(['email' => $email])) {
                            $context->buildViolation('Этот email уже используется другим пользователем.')
                                ->addViolation();
                            return;
                        }
                    }
                }
            )]);
        yield TextField::new('contacts', 'Контакты');
        yield TextField::new('plainPassword', 'Пароль')
            ->setFormType(PasswordType::class)
            ->setRequired($pageName === Crud::PAGE_NEW)
            ->setFormTypeOption('constraints', $pageName === Crud::PAGE_NEW
                ? [new Assert\NotBlank(), new Assert\Length(min: 8)]
                : [new Assert\Length(min: 8)])
            ->setHelp($pageName === Crud::PAGE_EDIT ? 'Оставьте пустым, чтобы сохранить текущий пароль.' : 'Не менее 8 символов.')
            ->onlyOnForms();
    }

    public function persistEntity(EntityManagerInterface $entityManager, object $entityInstance): void
    {
        $this->savePassword($entityInstance, true);
        parent::persistEntity($entityManager, $entityInstance);
    }

    public function updateEntity(EntityManagerInterface $entityManager, object $entityInstance): void
    {
        $this->savePassword($entityInstance, false);
        parent::updateEntity($entityManager, $entityInstance);
    }

    private function savePassword(object $entityInstance, bool $required): void
    {
        if (!$entityInstance instanceof Technican) {
            throw new \LogicException('Ожидалась сущность техника.');
        }

        $plainPassword = $entityInstance->getPlainPassword();
        if ($plainPassword === null || $plainPassword === '') {
            if ($required) {
                throw new \LogicException('Пароль техника обязателен.');
            }
            return;
        }

        $entityInstance->setPassword($this->passwordHasher->hashPassword($entityInstance, $plainPassword));
        $entityInstance->eraseCredentials();
    }
}
