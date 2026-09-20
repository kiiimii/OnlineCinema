<?php

namespace App\Entity;

use App\Repository\TechnicanRepository; 
use Doctrine\ORM\Mapping as ORM;
use Symfony\Component\Security\Core\User\PasswordAuthenticatedUserInterface;
use Symfony\Component\Security\Core\User\UserInterface;

#[ORM\Entity(repositoryClass: TechnicanRepository::class)]
#[ORM\Table(name: 'technican')]
class Technican implements UserInterface, PasswordAuthenticatedUserInterface
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'technican_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'technican_fullname', type: 'string', length: 30)]
    private ?string $fullname = null;

    #[ORM\Column(name: 'technican_contacts', type: 'string', length: 20, nullable: true)]
    private ?string $contacts = null;

    #[ORM\Column(name: 'technican_email', type: 'string', length: 30, unique: true)]
    private ?string $email = null;

    #[ORM\Column(name: 'technican_password', type: 'string', length: 250)]
    private ?string $password = null;

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getFullname(): ?string
    {
        return $this->fullname;
    }

    public function __toString(): string
    {
        return (string) $this->fullname;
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

    public function getRoles(): array
    {
        return ['ROLE_TECHNICAN', 'ROLE_USER'];
    }

    public function eraseCredentials(): void
    {
    }
}
