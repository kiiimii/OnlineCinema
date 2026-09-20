<?php

namespace App\Controller;

use App\Entity\MaintenanceTask;
use App\Entity\Technican;
use Doctrine\ORM\EntityManagerInterface;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

class TechnicanController extends AbstractController{
    #[Route('/technican', name:'app_technican_dashboard')]
    public function index(EntityManagerInterface $entityManager): Response
    {
        /** @var Technican $technican */
        $technican = $this->getUser();
        $tasks = $entityManager->getRepository(MaintenanceTask::class)->findBy(
            ['technican' => $technican],
            ['dueAt' => 'ASC']
        );

        return $this->render('technican/index.html.twig',[
            'technican'=>$technican,
            'tasks' => $tasks,
        ]);
    }

    #[Route('/technican/task/{id}/start', name: 'app_technican_task_start', methods: ['POST'])]
    public function start(MaintenanceTask $task, Request $request, EntityManagerInterface $entityManager): Response
    {
        $this->denyAccessUnlessGranted('ROLE_TECHNICAN');
        if (!$this->isCsrfTokenValid('task_' . $task->getId(), (string) $request->request->get('_token')) || $task->getTechnican() !== $this->getUser()) {
            throw $this->createAccessDeniedException();
        }
        $task->start();
        $entityManager->flush();
        $this->addFlash('success', 'Задача взята в работу.');
        return $this->redirectToRoute('app_technican_dashboard');
    }

    #[Route('/technican/task/{id}/complete', name: 'app_technican_task_complete', methods: ['POST'])]
    public function complete(MaintenanceTask $task, Request $request, EntityManagerInterface $entityManager): Response
    {
        $this->denyAccessUnlessGranted('ROLE_TECHNICAN');
        if (!$this->isCsrfTokenValid('task_' . $task->getId(), (string) $request->request->get('_token')) || $task->getTechnican() !== $this->getUser()) {
            throw $this->createAccessDeniedException();
        }
        $task->complete(trim((string) $request->request->get('completion_note')) ?: null);
        $entityManager->flush();
        $this->addFlash('success', 'Задача отмечена как выполненная.');
        return $this->redirectToRoute('app_technican_dashboard');
    }
}
