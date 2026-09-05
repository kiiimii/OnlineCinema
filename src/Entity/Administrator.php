<?php

namespace App\Entity;

use App\Repository\AdministratorRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Component\Security\Core\User\PasswordAuthenticatedUserInterface;
use Symfony\Component\Security\Core\User\UserInterface;

#[ORM\Entity(repositoryClass: AdministratorRepository::class)]
#[ORM\Table(name: 'administrator')]
class Administrator implements UserInterface, PasswordAuthenticatedUserInterface
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'administrator_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'administrator_fullname', type: 'string', length: 30)]
    private ?string $fullname = null;

    #[ORM\Column(name: 'administrator_contacts', type: 'string', length: 20, nullable: true)]
    private ?string $contacts = null;

    #[ORM\Column(name: 'administrator_email', type: 'string', length: 30, unique: true)]
    private ?string $email = null;

    #[ORM\Column(name: 'administrator_password', type: 'string', length: 250)]
    private ?string $password = null;

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getFullname(): ?string
    {
        return $this->fullname;
    }

    public function setFullname(string $fullname): self
    {
        $this->fullname = $fullname;
        return $this;
    }

    public function getContacts(): ?string
    {
        return $this->contacts;
    }

    public function setContacts(?string $contacts): self
    {
        $this->contacts = $contacts;
        return $this;
    }

    public function getEmail(): ?string
    {
        return $this->email;
    }

    public function setEmail(string $email): self
    {
        $this->email = $email;
        return $this;
    }

    public function getPassword(): ?string
    {
        return $this->password;
    }

    public function setPassword(string $password): self
    {
        $this->password = $password;
        return $this;
    }

    public function getUserIdentifier(): string
    {
        return (string) $this->email;
    }

    // КРИТИЧЕСКИ ВАЖНО: Все пользователи из этой таблицы автоматически получают ROLE_ADMIN!
    public function getRoles(): array
    {
        return ['ROLE_ADMIN', 'ROLE_USER'];
    }

    public function eraseCredentials(): void
    {
    }
}