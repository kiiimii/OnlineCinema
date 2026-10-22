<?php

namespace App\Tests\Controller\Admin;

use App\Controller\Admin\TechnicanCrudController;
use App\Entity\Technican;
use Doctrine\ORM\EntityManagerInterface;
use EasyCorp\Bundle\EasyAdminBundle\Config\Crud;
use PHPUnit\Framework\TestCase;
use Symfony\Component\PasswordHasher\Hasher\UserPasswordHasherInterface;

final class TechnicanCrudControllerTest extends TestCase
{
    public function testPasswordIsRequiredForRegistrationAndOptionalForEditing(): void
    {
        $controller = new TechnicanCrudController(
            $this->createStub(EntityManagerInterface::class),
            $this->createStub(UserPasswordHasherInterface::class),
        );

        foreach ([Crud::PAGE_NEW => true, Crud::PAGE_EDIT => false] as $page => $required) {
            $fields = iterator_to_array($controller->configureFields($page));
            $passwordField = end($fields)->getAsDto();

            self::assertSame('plainPassword', $passwordField->getProperty());
            self::assertSame($required, $passwordField->getFormTypeOption('required'));
        }
    }

    public function testCreationHashesPasswordBeforeSaving(): void
    {
        $technican = (new Technican())->setPlainPassword('new-secret-password');
        $entityManager = $this->createMock(EntityManagerInterface::class);
        $entityManager->expects(self::once())->method('persist')->with($technican);
        $entityManager->expects(self::once())->method('flush');
        $passwordHasher = $this->createMock(UserPasswordHasherInterface::class);
        $passwordHasher->expects(self::once())
            ->method('hashPassword')
            ->with($technican, 'new-secret-password')
            ->willReturn('hashed-password');

        (new TechnicanCrudController($entityManager, $passwordHasher))->persistEntity($entityManager, $technican);

        self::assertSame('hashed-password', $technican->getPassword());
        self::assertNull($technican->getPlainPassword());
    }

    public function testEditingWithoutNewPasswordKeepsExistingHash(): void
    {
        $technican = (new Technican())->setPassword('existing-hash');
        $entityManager = $this->createMock(EntityManagerInterface::class);
        $entityManager->expects(self::once())->method('persist')->with($technican);
        $entityManager->expects(self::once())->method('flush');
        $passwordHasher = $this->createMock(UserPasswordHasherInterface::class);
        $passwordHasher->expects(self::never())->method('hashPassword');

        (new TechnicanCrudController($entityManager, $passwordHasher))->updateEntity($entityManager, $technican);

        self::assertSame('existing-hash', $technican->getPassword());
    }

    public function testEditingWithNewPasswordReplacesHash(): void
    {
        $technican = (new Technican())->setPassword('existing-hash')->setPlainPassword('new-secret-password');
        $entityManager = $this->createMock(EntityManagerInterface::class);
        $entityManager->expects(self::once())->method('persist')->with($technican);
        $entityManager->expects(self::once())->method('flush');
        $passwordHasher = $this->createMock(UserPasswordHasherInterface::class);
        $passwordHasher->expects(self::once())
            ->method('hashPassword')
            ->with($technican, 'new-secret-password')
            ->willReturn('new-hash');

        (new TechnicanCrudController($entityManager, $passwordHasher))->updateEntity($entityManager, $technican);

        self::assertSame('new-hash', $technican->getPassword());
        self::assertNull($technican->getPlainPassword());
    }
}
