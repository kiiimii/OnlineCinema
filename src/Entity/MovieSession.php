<?php

namespace App\Entity;

use App\Repository\MovieSessionRepository;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: MovieSessionRepository::class)]
#[ORM\Table(name: 'session')] // Мапим именно на вашу таблицу session
class MovieSession
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'session_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'session_date', type: 'datetime')]
    private ?\DateTimeInterface $sessionDate = null;

    // Связь: много сеансов ведут к одному фильму
    #[ORM\ManyToOne(targetEntity: Film::class, inversedBy: 'sessions')]
    #[ORM\JoinColumn(name: 'film_id', referencedColumnName: 'film_id', nullable: false)]
    private ?Film $film = null;

    // Связь: много сеансов могут проходить в одном зале
    #[ORM\ManyToOne(targetEntity: Hall::class)]
    #[ORM\JoinColumn(name: 'hall_number', referencedColumnName: 'hall_number', nullable: true)]
    private ?Hall $hall = null;

    #[ORM\ManyToOne(targetEntity: Administrator::class)]
    #[ORM\JoinColumn(name: 'administrator_id', referencedColumnName: 'administrator_id', nullable: true, onDelete: 'SET NULL')]
    private ?Administrator $administrator = null;

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getSessionDate(): ?\DateTimeInterface
    {
        return $this->sessionDate;
    }

    public function setSessionDate(\DateTimeInterface $sessionDate): self
    {
        $this->sessionDate = $sessionDate;
        return $this;
    }

    public function getFilm(): ?Film
    {
        return $this->film;
    }

    public function setFilm(?Film $film): self
    {
        $this->film = $film;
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

    public function getAdministrator(): ?Administrator
    {
        return $this->administrator;
    }

    public function setAdministrator(?Administrator $administrator): self
    {
        $this->administrator = $administrator;
        return $this;
    }
}
