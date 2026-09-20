<?php

namespace App\Entity;

use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity]
#[ORM\Table(name: 'maintenance_task')]
class MaintenanceTask
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(name: 'task_id', type: 'integer')]
    private ?int $id = null;

    #[ORM\Column(type: 'string', length: 120)]
    private string $title;

    #[ORM\Column(type: 'text', nullable: true)]
    private ?string $description = null;

    #[ORM\Column(name: 'task_type', type: 'string', length: 30)]
    private string $type = 'inspection';

    #[ORM\Column(type: 'string', length: 15)]
    private string $priority = 'normal';

    #[ORM\Column(name: 'task_status', type: 'string', length: 20)]
    private string $status = 'new';

    #[ORM\ManyToOne(targetEntity: Hall::class)]
    #[ORM\JoinColumn(name: 'hall_number', referencedColumnName: 'hall_number', nullable: true, onDelete: 'SET NULL')]
    private ?Hall $hall = null;

    #[ORM\ManyToOne(targetEntity: Technican::class)]
    #[ORM\JoinColumn(name: 'technican_id', referencedColumnName: 'technican_id', nullable: true, onDelete: 'SET NULL')]
    private ?Technican $technican = null;

    #[ORM\Column(name: 'created_at', type: 'datetime_immutable')]
    private \DateTimeImmutable $createdAt;

    #[ORM\Column(name: 'due_at', type: 'datetime', nullable: true)]
    private ?\DateTimeInterface $dueAt = null;

    #[ORM\Column(name: 'started_at', type: 'datetime', nullable: true)]
    private ?\DateTimeInterface $startedAt = null;

    #[ORM\Column(name: 'completed_at', type: 'datetime', nullable: true)]
    private ?\DateTimeInterface $completedAt = null;

    #[ORM\Column(name: 'completion_note', type: 'text', nullable: true)]
    private ?string $completionNote = null;

    public function __construct() { $this->createdAt = new \DateTimeImmutable(); }
    public function getId(): ?int { return $this->id; }
    public function getTitle(): string { return $this->title; }
    public function setTitle(string $title): self { $this->title = $title; return $this; }
    public function getDescription(): ?string { return $this->description; }
    public function setDescription(?string $description): self { $this->description = $description; return $this; }
    public function getType(): string { return $this->type; }
    public function setType(string $type): self { $this->type = $type; return $this; }
    public function getPriority(): string { return $this->priority; }
    public function setPriority(string $priority): self { $this->priority = $priority; return $this; }
    public function getStatus(): string { return $this->status; }
    public function setStatus(string $status): self { $this->status = $status; return $this; }
    public function getHall(): ?Hall { return $this->hall; }
    public function setHall(?Hall $hall): self { $this->hall = $hall; return $this; }
    public function getTechnican(): ?Technican { return $this->technican; }
    public function setTechnican(?Technican $technican): self { $this->technican = $technican; return $this; }
    public function getDueAt(): ?\DateTimeInterface { return $this->dueAt; }
    public function setDueAt(?\DateTimeInterface $dueAt): self { $this->dueAt = $dueAt; return $this; }
    public function getCompletionNote(): ?string { return $this->completionNote; }
    public function setCompletionNote(?string $note): self { $this->completionNote = $note; return $this; }
    public function start(): void { $this->status = 'in_progress'; $this->startedAt = new \DateTime(); }
    public function complete(?string $note): void { $this->status = 'done'; $this->completedAt = new \DateTime(); $this->completionNote = $note; }
}
