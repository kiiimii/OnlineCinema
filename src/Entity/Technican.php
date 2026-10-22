<?php

namespace App\Entity;

use App\Repository\TechnicanRepository; 
use Doctrine\ORM\Mapping as ORM;
use Symfony\Bridge\Doctrine\Validator\Constraints\UniqueEntity;
use Symfony\Component\Security\Core\User\PasswordAuthenticatedUserInterface;
use Symfony\Component\Security\Core\User\UserInterface;
use Symfony\Component\Validator\Constraints as Assert;

#[ORM\Entity(repositoryClass: TechnicanRepository::class)]
#[ORM\Table(name: 'technican')]
#[UniqueEntity(fields: ['email'], message: 'Этот email уже используется техником.')]
class Technican implements UserInterface, PasswordAuthenticatedUserInterface
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'technican_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'technican_fullname', type: 'string', length: 30)]
    #[Assert\NotBlank]
    #[Assert\Length(max: 30)]
    private ?string $fullname = null;

    #[ORM\Column(name: 'technican_contacts', type: 'string', length: 20, nullable: true)]
    #[Assert\Length(max: 20)]
    private ?string $contacts = null;

    #[ORM\Column(name: 'technican_email', type: 'string', length: 30, unique: true)]
    #[Assert\NotBlank]
    #[Assert\Email]
    #[Assert\Length(max: 30)]
    private ?string $email = null;

    #[ORM\Column(name: 'technican_password', type: 'string', length: 250)]
    private ?string $password = null;

    private ?string $plainPassword = null;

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

    public function getPlainPassword(): ?string
    {
        return $this->plainPassword;
    }

    public function setPlainPassword(?string $plainPassword): self
    {
        $this->plainPassword = $plainPassword;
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
        $this->plainPassword = null;
    }
}
