<?php

namespace App\Entity;

use App\Repository\TicketRepository;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: TicketRepository::class)]
#[ORM\Table(name: 'ticket')]
class Ticket
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'ticket_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(name: 'ticket_status', type: 'string', length: 10)] // 'booked', 'sold'
    private ?string $status = null;

    #[ORM\Column(name: 'ticket_qrcode', type: 'string', length: 441)]
    private ?string $qrcode = null;

    #[ORM\Column(name: 'ticket_price', type: 'decimal', precision: 10, scale: 2, nullable: true)]
    private ?string $price = null;

    #[ORM\ManyToOne(targetEntity: MovieSession::class)]
    #[ORM\JoinColumn(name: 'session_id', referencedColumnName: 'session_id', nullable: false)]
    private ?MovieSession $session = null;

    #[ORM\ManyToOne(targetEntity: Place::class)]
    #[ORM\JoinColumn(name: 'place_id', referencedColumnName: 'place_id', nullable: true)]
    private ?Place $place = null;

    #[ORM\ManyToOne(targetEntity: Orders::class)]
    #[ORM\JoinColumn(name: 'order_id', referencedColumnName: 'order_id', nullable: true)]
    private ?Orders $order = null;

    public function getOrder(): ?Orders
    {
        return $this->order;
    }

    public function getPrice(): ?string
    {
        if (!$this->price) {
            return null;
        }

        $numericPrice = str_replace('$', '', $this->price);

        $floatPrice = (float) $numericPrice;

        return $floatPrice . ' ₽';
    }

    public function setPrice(?string $price): self
    {
        $this->price = $price;
        return $this;
    }

    public function setOrder(?Orders $order): self
    {
        $this->order = $order;
        return $this;
    }

    public function getId(): ?int
    {
        return $this->id;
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

    public function getQrcode(): ?string
    {
        return $this->qrcode;
    }

    public function setQrcode(string $qrcode): self
    {
        $this->qrcode = $qrcode;
        return $this;
    }

    public function getSession(): ?MovieSession
    {
        return $this->session;
    }

    public function setSession(?MovieSession $session): self
    {
        $this->session = $session;
        return $this;
    }

    public function getPlace(): ?Place
    {
        return $this->place;
    }

    public function setPlace(?Place $place): self
    {
        $this->place = $place;
        return $this;
    }
}