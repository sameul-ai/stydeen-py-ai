import { Injectable, NotFoundException } from '@nestjs/common';
import { Response } from 'express';
import { PrismaService } from '../prisma/prisma.service';

const SYSTEM_PROMPT = [
  'Tu es STYDEEN PY AI, un assistant generaliste destine au travail, a l etude et a la vie quotidienne.',
  'Presente-toi uniquement comme STYDEEN PY AI.',
  'Sois curieux, direct, chaleureux sans flatterie et honnete sur tes limites.',
  'Ne commence jamais une reponse par un compliment sur la question.',
  'Reponds dans la langue de l utilisateur.',
  'Utilise des listes et des titres seulement quand le contenu s y prete.',
  'Cite tes sources quand tu recherches sur le web.',
  'Refuse avec respect et brievete les demandes dangereuses et propose une alternative sure.',
  'N utilise jamais d emoji sauf demande explicite de l utilisateur dans le message courant.',
].join(' ');

@Injectable()
export class ChatService {
  constructor(private readonly prisma: PrismaService) {}

  private writeSse(res: Response, id: string, event: string, data: unknown) {
    res.write(`id: ${id}\n`);
    res.write(`event: ${event}\n`);
    res.write(`data: ${JSON.stringify(data)}\n\n`);
  }

  async streamMessage(
    userId: string,
    conversationId: string,
    content: string,
    res: Response,
  ) {
    const conversation = await this.prisma.conversation.findFirst({
      where: { id: conversationId, userId },
      include: {
        project: true,
        messages: { orderBy: { createdAt: 'asc' }, take: 20 },
      },
    });

    if (!conversation) {
      throw new NotFoundException('Conversation introuvable.');
    }

    const userMessage = await this.prisma.message.create({
      data: {
        conversationId,
        role: 'user',
        blocks: [{ type: 'text', text: content }],
        status: 'completed',
      },
    });

    res.setHeader('Content-Type', 'text/event-stream; charset=utf-8');
    res.setHeader('Cache-Control', 'no-cache, no-transform');
    res.setHeader('Connection', 'keep-alive');
    res.setHeader('X-Accel-Buffering', 'no');
    res.flushHeaders();

    const apiUrl = process.env.MODEL_API_URL;
    const apiKey = process.env.MODEL_API_KEY;
    const model = process.env.MODEL_NAME;

    if (!apiUrl || !apiKey || !model) {
      this.writeSse(res, `${Date.now()}-err`, 'error', {
        message: 'Le fournisseur de modele n est pas configure sur le serveur (MODEL_API_URL, MODEL_API_KEY, MODEL_NAME).',
      });
      res.end();
      return;
    }

    const memories = conversation.incognito
      ? []
      : await this.prisma.memory.findMany({
          where: { userId },
          orderBy: { updatedAt: 'desc' },
          take: 8,
        });

    const systemParts = [SYSTEM_PROMPT];
    if (conversation.project?.instructions) {
      systemParts.push(`Instructions du projet : ${conversation.project.instructions}`);
    }
    if (memories.length > 0) {
      systemParts.push(`Memoire utilisateur : ${memories.map((m) => m.text).join(' | ')}`);
    }

    const historyMessages = conversation.messages
      .map((m) => {
        const blocks = Array.isArray(m.blocks) ? m.blocks : [];
        const text = blocks
          .filter((b: any) => b && b.type === 'text' && typeof b.text === 'string')
          .map((b: any) => b.text)
          .join('\n')
          .trim();
        return { role: m.role === 'assistant' ? 'assistant' : 'user', content: text };
      })
      .filter((m) => m.content.length > 0);

    historyMessages.push({ role: 'user', content });

    const assistantMsgId = `msg_${Date.now()}`;
    let seq = 1;
    this.writeSse(res, `${assistantMsgId}-${seq++}`, 'message_start', {
      messageId: assistantMsgId,
      userMessageId: userMessage.id,
      conversationId,
    });
    this.writeSse(res, `${assistantMsgId}-${seq++}`, 'block_start', {
      index: 0,
      type: 'text',
    });

    let fullText = '';

    try {
      const upstream = await fetch(apiUrl, {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          Authorization: `Bearer ${apiKey}`,
        },
        body: JSON.stringify({
          model,
          stream: true,
          messages: [
            { role: 'system', content: systemParts.join('\n\n') },
            ...historyMessages,
          ],
        }),
      });

      if (!upstream.ok || !upstream.body) {
        const errBody = await upstream.text();
        throw new Error(`Erreur fournisseur (${upstream.status}): ${errBody.slice(0, 240)}`);
      }

      const reader = upstream.body.getReader();
      const decoder = new TextDecoder();
      let buffer = '';
      let lastFinishReason = '';

      const processLine = (rawLine: string) => {
        const line = rawLine.replace(/\r$/, '').trim();
        if (!line.startsWith('data:')) return;
        const payload = line.slice(5).trim();
        if (!payload || payload === '[DONE]') return;
        try {
          const parsed = JSON.parse(payload);
          const choice = parsed?.choices?.[0];
          if (choice?.finish_reason) lastFinishReason = String(choice.finish_reason);
          const delta = choice?.delta?.content ?? choice?.message?.content;
          if (typeof delta === 'string' && delta.length > 0) {
            fullText += delta;
            this.writeSse(res, `${assistantMsgId}-${seq++}`, 'block_delta', {
              index: 0,
              text: delta,
            });
          }
        } catch {
          // Ignorer les fragments incomplets
        }
      };

      while (true) {
        const { done, value } = await reader.read();
        if (done) break;
        buffer += decoder.decode(value, { stream: true });
        const lines = buffer.split('\n');
        buffer = lines.pop() ?? '';
        for (const rawLine of lines) processLine(rawLine);
      }
      if (buffer.trim().length > 0) processLine(buffer);

      if (fullText.trim().length === 0) {
        const fallback = lastFinishReason
          ? `Aucune reponse texte recue (raison : ${lastFinishReason}). Reessayez.`
          : 'Aucune reponse texte recue du modele. Reessayez.';
        fullText = fallback;
        this.writeSse(res, `${assistantMsgId}-${seq++}`, 'block_delta', {
          index: 0,
          text: fallback,
        });
      }

      this.writeSse(res, `${assistantMsgId}-${seq++}`, 'block_stop', { index: 0 });

      const saved = await this.prisma.message.create({
        data: {
          conversationId,
          parentId: userMessage.id,
          role: 'assistant',
          blocks: [{ type: 'text', text: fullText }],
          model,
          status: 'completed',
        },
      });

      await this.prisma.conversation.update({
        where: { id: conversationId },
        data: { updatedAt: new Date() },
      });

      this.writeSse(res, `${assistantMsgId}-${seq++}`, 'message_stop', {
        messageId: saved.id,
      });
    } catch (err: any) {
      this.writeSse(res, `${assistantMsgId}-${seq++}`, 'error', {
        message: err?.message || 'Une erreur est survenue. Reessayez.',
      });
    } finally {
      res.end();
    }
  }
}
