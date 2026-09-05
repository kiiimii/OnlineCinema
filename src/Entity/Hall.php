<?php

namespace App\Entity;

use App\Repository\HallRepository;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: HallRepository::class)]
#[ORM\Table(name: 'hall')]
class Hall
{
    #[ORM\Id]
    #[ORM\Column(name: 'hall_number', type: 'integer')]
    private ?int $id = null; // Это наш hall_number

    #[ORM\Column(name: 'hall_type', type: 'string', length: 15)] // VIP, IMAX, Standart
    private ?string $type = null;

    #[ORM\Column(name: 'hall_capacity', type: 'integer')]
    private ?int $capacity = null;

    #[ORM\Column(name: 'hall_status', type: 'string', length: 10)]
    private ?string $status = null;

    public function getId(): ?int
    {
        return $this->id;
    }

    public function setId(int $id): self
    {
        $this->id = $id;
        return $this;
    }

    public function __toString(): string
    {
        return sprintf('Зал №%d (%s)', $this->id, $this->type);
    }

    public function getType(): ?string
    {
        return $this->type;
    }

    public function setType(string $type): self
    {
        $this->type = $type;
        return $this;
    }

    public function getCapacity(): ?int
    {
        return $this->capacity;
    }

    public function setCapacity(int $capacity): self
    {
        $this->capacity = $capacity;
        return $this;
    }

    public function getStatus(): ?string
    {
        return $this->status;
    }

    public function setStatus(string $status): self
    {
        $this->status = $status;
        return $this;
    }
}