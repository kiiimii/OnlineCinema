<?php

namespace App\Entity;

use App\Repository\FilmRepository;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: FilmRepository::class)]
#[ORM\Table(name: 'film')]
class Film
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'film_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'film_name', type: 'string', length: 30)]
    private ?string $name = null;

    #[ORM\Column(name: 'film_genre', type: 'string', length: 20, nullable: true)]
    private ?string $genre = null;

    #[ORM\Column(name: 'film_duration', type: 'integer')]
    private ?int $duration = null;

    #[ORM\Column(name: 'film_restriction', type: 'string', length: 20)] 
    private ?string $restriction = null;

    #[ORM\Column(name: 'film_poster', type: 'string', length: 255, nullable: true)]
    private ?string $poster = null;

    #[ORM\Column(name: 'film_rental_period', type: 'date')]
    private ?\DateTimeInterface $rentalPeriod = null;

    #[ORM\Column(name: 'company_name', type: 'string', length: 30, nullable: true)]
    private ?string $companyName = null;

    // у одного фильма много сеансов
    #[ORM\OneToMany(mappedBy: 'film', targetEntity: MovieSession::class)]
    private Collection $sessions;

    public function __construct()
    {
        $this->sessions = new ArrayCollection();
    }

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getName(): ?string
    {
        return $this->name;
    }

    public function setName(string $name): self
    {
        $this->name = $name;
        return $this;
    }

    #[ORM\Column(name: 'film_description', type: 'text', nullable: true)]
    private ?string $description = null;

    public function getPosterUrl(): string
    {

        if (str_starts_with($this->poster, 'http://') || str_starts_with($this->poster, 'https://')) {
            return $this->poster;
        }

        return '/uploads/posters/' . $this->poster;
    }

    public function getGenre(): ?string
    {
        return $this->genre;
    }

    public function setGenre(?string $genre): self
    {
        $this->genre = $genre;
        return $this;
    }

    public function getPoster(): ?string
    {
        return $this->poster;
    }

    public function setPoster(?string $poster): self
    {
        $this->poster = $poster;
        return $this;
    }

    public function getDescription(): ?string
    {
        return $this->description;
    }
    
    public function __toString(): string
    {
        return (string) $this->name;
    }

    public function setDescription(?string $description): self
    {
        $this->description = $description;
        return $this;
    }

    public function getDuration(): ?int
    {
        return $this->duration;
    }

    public function setDuration(int $duration): self
    {
        $this->duration = $duration;
        return $this;
    }

    public function getRestriction(): ?string
    {
        return $this->restriction;
    }

    public function setRestriction(string $restriction): self
    {
        $this->restriction = $restriction;
        return $this;
    }

    public function getRentalPeriod(): ?\DateTimeInterface
    {
        return $this->rentalPeriod;
    }

    public function setRentalPeriod(\DateTimeInterface $rentalPeriod): self
    {
        $this->rentalPeriod = $rentalPeriod;
        return $this;
    }

    public function getCompanyName(): ?string
    {
        return $this->companyName;
    }

    public function setCompanyName(?string $companyName): self
    {
        $this->companyName = $companyName;
        return $this;
    }

    /**
     * @return Collection<int, MovieSession>
     */
    public function getSessions(): Collection
    {
        return $this->sessions;
    }
}