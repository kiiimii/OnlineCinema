<?php

namespace App\Entity;

use App\Repository\PlaceRepository;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: PlaceRepository::class)]
#[ORM\Table(name: 'place')]
class Place
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'place_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'place_row', type: 'integer')]
    private ?int $row = null;

    #[ORM\Column(name: 'place_number', type: 'integer')]
    private ?int $number = null;

    // Место жестко связано со своим залом
    #[ORM\ManyToOne(targetEntity: Hall::class)]
    #[ORM\JoinColumn(name: 'hall_number', referencedColumnName: 'hall_number', nullable: false)]
    private ?Hall $hall = null;

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getRow(): ?int
    {
        return $this->row;
    }

    public function setRow(int $row): self
    {
        $this->row = $row;
        return $this;
    }

    public function getNumber(): ?int
    {
        return $this->number;
    }

    public function setNumber(int $number): self
    {
        $this->number = $number;
        return $this;
    }

    public function getHall(): ?Hall
    {
        return $this->hall;
    }

    public function setHall(?Hall $hall): self
    {
        $this->hall = $hall;
        return $this;
    }
}