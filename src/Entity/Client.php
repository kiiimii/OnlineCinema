<?php

namespace App\Entity;

use App\Repository\ClientRepository;
use Doctrine\ORM\Mapping as ORM;
use Symfony\Component\Security\Core\User\PasswordAuthenticatedUserInterface;
use Symfony\Component\Security\Core\User\UserInterface;

#[ORM\Entity(repositoryClass: ClientRepository::class)]
#[ORM\Table(name: 'client')] // Связываем PHP-класс с вашей таблицей client
class Client implements UserInterface, PasswordAuthenticatedUserInterface
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'client_id', type: 'integer')] // Карта на колонку client_id
    private ?int $id = null;

    #[ORM\Column(name: 'client_fullname', type: 'string', length: 30)] // Карта на client_fullname
    private ?string $fullname = null;

    #[ORM\Column(name: 'client_email', type: 'string', length: 30, unique: true)] // Карта на client_email
    private ?string $email = null;

    #[ORM\Column(name: 'client_password', type: 'string', length: 250)] // Карта на client_password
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

    public function getEmail(): ?string
    {
        return $this->email;
    }

    public function setEmail(string $email): self
    {
        $this->email = $email;
        return $this;
    }

    // Возвращает хэш пароля (требуется для безопасности)
    public function getPassword(): ?string
    {
        return $this->password;
    }

    public function setPassword(string $password): self
    {
        $this->password = $password;
        return $this;
    }

    // Возвращает уникальный идентификатор пользователя (у нас это email)
    public function getUserIdentifier(): string
    {
        return (string) $this->email;
    }

    // Возвращает роли. Так как в БД нет ролей, даем всем стандартную ROLE_USER
    public function getRoles(): array
    {
        return ['ROLE_USER'];
    }

    public function eraseCredentials(): void
    {
        // Очистка временных чувствительных данных, если они есть
    }
}